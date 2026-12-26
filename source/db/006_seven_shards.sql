-- A Legendary takes 7 shards, an Epic still 6, and every drop chance goes up a little: 18% on Easy, 30% on Normal, 80% on Nightmare.
-- The next shard is still certain once the chances add up to 1.5. Anyone who already unlocked Krampus keeps him, with a full set
alter table game.players drop constraint players_shards_check;
alter table game.players add constraint players_shards_check check (shards between 0 and 7);
update game.players set shards=7 where krampus_at is not null;
create or replace function game.odds(d int) returns numeric language sql immutable set search_path='' as $$ select (array[0.18,0.30,0.80])[d+1] $$;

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
 return json_build_object('me',game.stats(pid),'drop',false); end $$;


create or replace function game.give_shards(p_name text, n int) returns text language plpgsql set search_path='' as $$
declare r game.players; begin
 update game.players set shards=greatest(0,least(7,shards+n)), krampus_at=case when shards+n>=7 then coalesce(krampus_at,now()) end where name_key=lower(game.clean(p_name)) returning * into r;
 if r.id is null then return 'No player has that name'; end if; return r.name||' has '||r.shards||' of 7 shards'||case when r.krampus_at is not null then ', Krampus unlocked' else '' end; end $$;
revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_save(text,json) from public, authenticated;
grant execute on function public.sb_save(text,json) to anon;
