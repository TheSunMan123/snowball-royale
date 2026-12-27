-- Headless Horseman shards, from Adventure. The first time you beat him always gives one, after that 30% per win. The Hollow Road gives one 20% of the time
-- Six unlock him. The same luck rule as the raids: every miss adds its chance, and at 1.5 the next one is certain
alter table game.players add horseman_shards smallint not null default 0 check (horseman_shards between 0 and 6), add horseman_luck numeric not null default 0, add horseman_at timestamptz;
do $$ declare c text; begin select conname into c from pg_constraint where conrelid='game.matches'::regclass and contype='c' and pg_get_constraintdef(oid) like '%ffa%'; execute format('alter table game.matches drop constraint %I',c); end $$;
alter table game.matches add constraint matches_kind_check check (kind in ('ffa','teams','krampus','dragon','rider','road'));

create or replace function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with a as (select * from game.matches where player_id=pid), m as (select * from a where kind not in ('rider','road')), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'display',p.display,'since',p.created_at,'shards',p.shards,'luck',p.luck,'krampus',p.krampus_at is not null,
  'shogun',json_build_object('shards',p.shogun_shards,'luck',p.shogun_luck,'owned',p.shogun_at is not null),
  'horseman',json_build_object('shards',p.horseman_shards,'luck',p.horseman_luck,'owned',p.horseman_at is not null),
  'mjolnir',json_build_object('shards',0,'luck',0,'owned',p.mjolnir_loan,'loan',p.mjolnir_loan),
  'story',p.story,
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
   if hit then update game.players set shards=least(7,shards+1), luck=0, krampus_at=case when shards+1>=7 then now() end where id=pid; else update game.players set luck=luck+c where id=pid; end if;
  else
   if hit then update game.players set shogun_shards=least(6,shogun_shards+1), shogun_luck=0, shogun_at=case when shogun_shards+1>=6 then now() end where id=pid; else update game.players set shogun_luck=shogun_luck+c where id=pid; end if;
  end if;
  if hit then update game.matches set shard=true where id=m.id; end if;
  return json_build_object('me',game.stats(pid),'drop',hit,'rolled',true);
 end if;
 -- Adventure: the road only counts for somebody who has beaten him
 if m.kind in ('rider','road') and m.won and p.horseman_at is null and m.rounds>=4 and m.secs>=30 then
  if m.kind='rider' and not exists(select 1 from game.matches where player_id=pid and kind='rider' and shard) then c := 1; hit := true;
  elsif m.kind='road' and coalesce((p.story->'woods'->>14)::int,0)<1 and not exists(select 1 from game.matches where player_id=pid and kind='rider' and won) then return json_build_object('me',game.stats(pid),'drop',false);
  else c := case m.kind when 'rider' then .3 else .2 end; hit := p.horseman_luck+c>=1.5 or random()<c; end if;
  if hit then update game.players set horseman_shards=least(6,horseman_shards+1), horseman_luck=case when c=1 then horseman_luck else 0 end, horseman_at=case when horseman_shards+1>=6 then now() end where id=pid; update game.matches set shard=true where id=m.id;
  else update game.players set horseman_luck=horseman_luck+c where id=pid; end if;
  return json_build_object('me',game.stats(pid),'drop',hit,'rolled',true);
 end if;
 return json_build_object('me',game.stats(pid),'drop',false); end $$;

create or replace function public.sb_owns(p_ticket text) returns json language sql stable security definer set search_path='' as $$
 select json_build_object('krampus',coalesce(bool_or(p.krampus_at is not null),false),'shogun',coalesce(bool_or(p.shogun_at is not null),false),'mjolnir',coalesce(bool_or(p.mjolnir_loan),false),'horseman',coalesce(bool_or(p.horseman_at is not null),false)) from game.sessions s join game.players p on p.id=s.player_id where s.ticket=p_ticket and s.ticket_at>now()-interval '15 minutes' $$;

-- Adventure now has two worlds
create or replace function public.sb_story(p_token text, p_story jsonb) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); w text; a jsonb; old jsonb; res jsonb; begin
 if pid is null then return json_build_object('error','login'); end if;
 if jsonb_typeof(p_story) is distinct from 'object' or length(p_story::text)>2000 then return json_build_object('error','bad'); end if;
 select story into res from game.players where id=pid for update;
 foreach w in array array['woods','kingdom'] loop
  a := p_story->w; if jsonb_typeof(a) is distinct from 'array' then continue; end if;
  old := coalesce(res->w,'[]'::jsonb);
  res := jsonb_set(res,array[w],(select coalesce(jsonb_agg(x order by n),'[]'::jsonb) from (
   select n, greatest(coalesce(case when jsonb_typeof(a->n)='number' then least(3,greatest(0,floor((a->>n)::numeric)))::int end,0),coalesce((old->>n)::int,0)) x
   from generate_series(0,least(15,greatest(jsonb_array_length(a),jsonb_array_length(old)))-1) n) q));
 end loop;
 update game.players set story=res,last_seen=now() where id=pid;
 return json_build_object('me',game.stats(pid)); end $$;

-- for the owner: select game.give_horseman('Name',6); sets how many he has
create function game.give_horseman(p_name text, p_n int) returns text language plpgsql set search_path='' as $$
declare r game.players; begin
 update game.players set horseman_shards=least(6,greatest(0,p_n)), horseman_luck=0, horseman_at=case when p_n>=6 then coalesce(horseman_at,now()) end where name_key=lower(game.clean(p_name)) returning * into r;
 if r.id is null then return 'No player has that name'; end if; return r.name||' has '||r.horseman_shards||' of 6 Horseman shards'; end $$;

revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_owns(text), public.sb_save(text,json), public.sb_story(text,jsonb) from public, authenticated;
grant execute on function public.sb_owns(text), public.sb_save(text,json), public.sb_story(text,jsonb) to anon;
