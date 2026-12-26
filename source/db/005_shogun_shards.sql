-- The Wandering Shogun: his shards drop from the ice dragon's raid, with the same odds and rules as Krampus's
alter table game.players add shogun_shards smallint not null default 0 check (shogun_shards between 0 and 6), add shogun_luck numeric not null default 0, add shogun_at timestamptz;

create or replace function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with m as (select * from game.matches where player_id=pid), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'since',p.created_at,'shards',p.shards,'luck',p.luck,'krampus',p.krampus_at is not null,
  'shogun',json_build_object('shards',p.shogun_shards,'luck',p.shogun_luck,'owned',p.shogun_at is not null),
  'games',(select count(*) from r),'wins',(select count(*) from r where won),
  'raids',(select count(*) from b),'raidWins',(select count(*) from b where won),
  'hits',(select coalesce(sum(hits),0) from m),'kos',(select coalesce(sum(kos),0) from m),'blocks',(select coalesce(sum(blocks),0) from m),'secs',(select coalesce(sum(secs),0) from m),
  'chars',(select coalesce(json_agg(x order by x.games desc, x.wins desc, x.char),'[]') from (select char,count(*) games,count(*) filter(where won) wins from m group by char) x),
  'boss',(select coalesce(json_agg(y),'[]') from (select kind,dif,count(*) games,count(*) filter(where won) wins from b group by kind,dif) y))
 from game.players p where p.id=pid $$;

create or replace function public.sb_save(p_token text, p_match json) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); mid text := left(p_match->>'id',40); m game.matches; p game.players; c numeric; l numeric; hit boolean := false; begin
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
 if m.kind in ('krampus','dragon') and m.won and (case m.kind when 'krampus' then p.krampus_at else p.shogun_at end) is null and m.rounds>=5 and m.secs>=45 then
  if m.hits<3 then return json_build_object('me',game.stats(pid),'drop',false,'lazy',true); end if;
  c := game.odds(m.dif); l := case m.kind when 'krampus' then p.luck else p.shogun_luck end; hit := l+c>=1.5 or random()<c;
  if m.kind='krampus' then
   if hit then update game.players set shards=least(6,shards+1), luck=0, krampus_at=case when shards+1>=6 then now() end where id=pid; else update game.players set luck=luck+c where id=pid; end if;
  else
   if hit then update game.players set shogun_shards=least(6,shogun_shards+1), shogun_luck=0, shogun_at=case when shogun_shards+1>=6 then now() end where id=pid; else update game.players set shogun_luck=shogun_luck+c where id=pid; end if;
  end if;
  if hit then update game.matches set shard=true where id=m.id; end if;
  return json_build_object('me',game.stats(pid),'drop',hit,'rolled',true);
 end if;
 return json_build_object('me',game.stats(pid),'drop',false); end $$;

create or replace function public.sb_owns(p_ticket text) returns json language sql stable security definer set search_path='' as $$
 select json_build_object('krampus',coalesce(bool_or(p.krampus_at is not null),false),'shogun',coalesce(bool_or(p.shogun_at is not null),false)) from game.sessions s join game.players p on p.id=s.player_id where s.ticket=p_ticket and s.ticket_at>now()-interval '15 minutes' $$;

-- for the owner: select game.give_shogun('Name',6); works like give_shards
create function game.give_shogun(p_name text, n int) returns text language plpgsql set search_path='' as $$
declare r game.players; begin
 update game.players set shogun_shards=greatest(0,least(6,shogun_shards+n)), shogun_at=case when shogun_shards+n>=6 then coalesce(shogun_at,now()) end where name_key=lower(game.clean(p_name)) returning * into r;
 if r.id is null then return 'No player has that name'; end if; return r.name||' has '||r.shogun_shards||' of 6 Shogun shards'||case when r.shogun_at is not null then ', Shogun unlocked' else '' end; end $$;
create or replace view game.overview with (security_invoker=true) as select p.name, p.visits, count(m.id) matches, count(m.id) filter(where m.won) wins, round(100.0*count(m.id) filter(where m.won)/nullif(count(m.id),0)) win_pct,
 count(m.id) filter(where m.kind in ('krampus','dragon')) raids, count(m.id) filter(where m.won and m.kind in ('krampus','dragon')) raid_wins, round(coalesce(sum(m.secs),0)/60.0) minutes_played, p.created_at joined, p.last_seen, p.shards, p.krampus_at krampus_unlocked, p.shogun_shards, p.shogun_at shogun_unlocked
 from game.players p left join game.matches m on m.player_id=p.id group by p.id order by p.last_seen desc;

revoke all on all tables in schema game from public, anon, authenticated;
revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_owns(text), public.sb_save(text,json) from public, authenticated;
grant execute on function public.sb_owns(text), public.sb_save(text,json) to anon;
