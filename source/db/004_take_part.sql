-- A shard has to be earned: a player who did less than 3 damage in the raid gets no roll, so idling behind bots earns nothing.
-- Only the line with m.hits is new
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
  if m.hits<3 then return json_build_object('me',game.stats(pid),'drop',false,'lazy',true); end if;
  c := game.odds(m.dif); hit := p.luck+c>=1.5 or random()<c;
  if hit then update game.players set shards=least(6,shards+1), luck=0, krampus_at=case when shards+1>=6 then now() end where id=pid; update game.matches set shard=true where id=m.id;
  else update game.players set luck=luck+c where id=pid; end if;
  return json_build_object('me',game.stats(pid),'drop',hit,'rolled',true);
 end if;
 return json_build_object('me',game.stats(pid),'drop',false); end $$;
revoke all on function public.sb_save(text,json) from public, authenticated;
grant execute on function public.sb_save(text,json) to anon;
