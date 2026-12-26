-- Krampus shards. Winning a Krampus raid can drop one, and six of them unlock him. The database rolls the dice, never the page.
alter table game.players add shards smallint not null default 0 check (shards between 0 and 6), add luck numeric not null default 0, add krampus_at timestamptz;
alter table game.matches add shard boolean not null default false;
alter table game.sessions add ticket text unique, add ticket_at timestamptz;

-- chance per win on Easy, Normal and Nightmare. Players win about 76%, 54% and 22% of those raids, so per raid played
-- Nightmare is only a little better. Chances add up while nothing drops, and at 1.5 the next shard is certain
create function game.odds(d int) returns numeric language sql immutable set search_path='' as $$ select (array[0.2,0.35,1.0])[d+1] $$;

create or replace function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with m as (select * from game.matches where player_id=pid), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'since',p.created_at,'shards',p.shards,'luck',p.luck,'krampus',p.krampus_at is not null,
  'games',(select count(*) from r),'wins',(select count(*) from r where won),
  'raids',(select count(*) from b),'raidWins',(select count(*) from b where won),
  'hits',(select coalesce(sum(hits),0) from m),'kos',(select coalesce(sum(kos),0) from m),'blocks',(select coalesce(sum(blocks),0) from m),'secs',(select coalesce(sum(secs),0) from m),
  'chars',(select coalesce(json_agg(x order by x.games desc, x.wins desc, x.char),'[]') from (select char,count(*) games,count(*) filter(where won) wins from m group by char) x),
  'boss',(select coalesce(json_agg(y),'[]') from (select kind,dif,count(*) games,count(*) filter(where won) wins from b group by kind,dif) y))
 from game.players p where p.id=pid $$;

create or replace function public.sb_save(p_token text, p_match json) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); mid text := left(p_match->>'id',40); m game.matches; p game.players; c numeric; hit boolean := false; begin
 if pid is null then return json_build_object('error','login'); end if;
 if mid is null or mid='' then return json_build_object('error','bad'); end if;
 select * into p from game.players where id=pid for update;
 select * into m from game.matches where player_id=pid and match_id=mid;
 if found then return json_build_object('me',game.stats(pid),'drop',m.shard); end if;
 if (select count(*) from game.matches where player_id=pid and at>now()-interval '1 hour')>=60 then return json_build_object('error','slow'); end if;
 begin
  insert into game.matches(player_id,match_id,mode,kind,dif,char,won,quit,players,rounds,hits,kos,blocks,taken,secs)
  values(pid,mid,p_match->>'mode',p_match->>'kind',case when p_match->>'kind' in ('krampus','dragon') then (p_match->>'dif')::smallint end,(p_match->>'char')::smallint,(p_match->>'won')::boolean and not coalesce((p_match->>'quit')::boolean,false),coalesce((p_match->>'quit')::boolean,false),
   (p_match->>'players')::smallint,(p_match->>'rounds')::smallint,(p_match->>'hits')::smallint,(p_match->>'kos')::smallint,(p_match->>'blocks')::smallint,(p_match->>'taken')::smallint,(p_match->>'secs')::int)
  returning * into m;
 exception when others then return json_build_object('error','bad'); end;
 update game.players set last_seen=now() where id=pid;
 -- a win too quick to be a real raid is saved, but can't drop anything
 if m.kind='krampus' and m.won and p.krampus_at is null and m.rounds>=5 and m.secs>=45 then
  c := game.odds(m.dif); hit := p.luck+c>=1.5 or random()<c;
  if hit then update game.players set shards=least(6,shards+1), luck=0, krampus_at=case when shards+1>=6 then now() end where id=pid; update game.matches set shard=true where id=m.id;
  else update game.players set luck=luck+c where id=pid; end if;
  return json_build_object('me',game.stats(pid),'drop',hit,'rolled',true);
 end if;
 return json_build_object('me',game.stats(pid),'drop',false); end $$;

-- online, a player shows the host a short-lived ticket, and the host asks the database whether that player really has Krampus
create function public.sb_ticket(p_token text) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); t text := encode(extensions.gen_random_bytes(16),'hex'); begin
 if pid is null then return json_build_object('error','login'); end if;
 update game.sessions set ticket=t, ticket_at=now() where token_hash=game.sha(p_token); return json_build_object('ticket',t); end $$;
create function public.sb_owns(p_ticket text) returns json language sql stable security definer set search_path='' as $$
 select json_build_object('krampus',exists(select 1 from game.sessions s join game.players p on p.id=s.player_id where s.ticket=p_ticket and s.ticket_at>now()-interval '15 minutes' and p.krampus_at is not null)) $$;

-- for the owner, in the SQL editor: select game.give_shards('Name',6); gives shards (a minus number takes them back)
create function game.give_shards(p_name text, n int) returns text language plpgsql set search_path='' as $$
declare r game.players; begin
 update game.players set shards=greatest(0,least(6,shards+n)), krampus_at=case when shards+n>=6 then coalesce(krampus_at,now()) end where name_key=lower(game.clean(p_name)) returning * into r;
 if r.id is null then return 'No player has that name'; end if; return r.name||' has '||r.shards||' of 6 shards'||case when r.krampus_at is not null then ', Krampus unlocked' else '' end; end $$;
create or replace view game.overview with (security_invoker=true) as select p.name, p.visits, count(m.id) matches, count(m.id) filter(where m.won) wins, round(100.0*count(m.id) filter(where m.won)/nullif(count(m.id),0)) win_pct,
 count(m.id) filter(where m.kind in ('krampus','dragon')) raids, count(m.id) filter(where m.won and m.kind in ('krampus','dragon')) raid_wins, round(coalesce(sum(m.secs),0)/60.0) minutes_played, p.created_at joined, p.last_seen, p.shards, p.krampus_at krampus_unlocked
 from game.players p left join game.matches m on m.player_id=p.id group by p.id order by p.last_seen desc;

revoke all on all tables in schema game from public, anon, authenticated;
revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_ticket(text), public.sb_owns(text), public.sb_save(text,json) from public, authenticated;
grant execute on function public.sb_ticket(text), public.sb_owns(text), public.sb_save(text,json) to anon;
