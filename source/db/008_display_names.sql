-- Display names. The username stays what you log in with; the display name is what other players see
alter table game.players add column display text;
create unique index players_display_key on game.players(lower(display)) where display is not null;
create or replace function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with m as (select * from game.matches where player_id=pid), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'display',p.display,'since',p.created_at,'shards',p.shards,'luck',p.luck,'krampus',p.krampus_at is not null,
  'shogun',json_build_object('shards',p.shogun_shards,'luck',p.shogun_luck,'owned',p.shogun_at is not null),
  'story',p.story,
  'games',(select count(*) from r),'wins',(select count(*) from r where won),
  'raids',(select count(*) from b),'raidWins',(select count(*) from b where won),
  'hits',(select coalesce(sum(hits),0) from m),'kos',(select coalesce(sum(kos),0) from m),'blocks',(select coalesce(sum(blocks),0) from m),'secs',(select coalesce(sum(secs),0) from m),
  'chars',(select coalesce(json_agg(x order by x.games desc, x.wins desc, x.char),'[]') from (select char,count(*) games,count(*) filter(where won) wins from m group by char) x),
  'boss',(select coalesce(json_agg(y),'[]') from (select kind,dif,count(*) games,count(*) filter(where won) wins from b group by kind,dif) y))
 from game.players p where p.id=pid $$;

-- same spelling rules as usernames. Nobody can use somebody else's username or display name. Empty goes back to the username
create function public.sb_display(p_token text, p_name text) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); n text := game.clean(left(p_name,40)); k text := lower(n); a text; begin
 if pid is null then return json_build_object('error','login'); end if;
 a := 'dn|'||pid::text; if game.recent(a,interval '1 hour')>=20 then return json_build_object('error','slow'); end if; insert into game.attempts(key) values(a);
 if n='' or exists(select 1 from game.players where id=pid and name=n) then update game.players set display=null where id=pid; return json_build_object('me',game.stats(pid)); end if;
 if char_length(n) not between 2 and 12 or n ~ '[^[:alnum:] ._''’-]' or n !~ '[[:alnum:]]' then return json_build_object('error','name'); end if;
 if k in ('you','guest','krampus','frostfang','bot','admin','host') or exists(select 1 from game.players where id<>pid and (name_key=k or lower(display)=k)) then return json_build_object('error','taken'); end if;
 begin update game.players set display=n where id=pid; exception when unique_violation then return json_build_object('error','taken'); end;
 return json_build_object('me',game.stats(pid)); end $$;
-- a new account can't take somebody's display name either
create or replace function public.sb_signup(p_name text, p_pass text) returns json language plpgsql security definer set search_path='' as $$
declare n text := game.clean(p_name); k text := lower(n); w text := 'new|'||game.ip(); pid uuid; begin
 if char_length(n) not between 2 and 12 or n ~ '[^[:alnum:] ._''’-]' or n !~ '[[:alnum:]]' then return json_build_object('error','name'); end if;
 if k in ('you','guest','krampus','frostfang','bot','admin','host') then return json_build_object('error','taken'); end if;
 if p_pass is null or p_pass !~ '^[0-9a-f]{64}$' then return json_build_object('error','pass'); end if;
 if exists(select 1 from game.players where name_key=k or lower(display)=k) then return json_build_object('error','taken'); end if;
 if game.recent(w,interval '1 hour')>=12 then return json_build_object('error','slow'); end if;
 insert into game.attempts(key) values(w);
 insert into game.players(name,name_key,pass,visits) values(n,k,extensions.crypt(p_pass,extensions.gen_salt('bf',10)),1) on conflict(name_key) do nothing returning id into pid;
 if pid is null then return json_build_object('error','taken'); end if;
 return json_build_object('token',game.open_session(pid),'me',game.stats(pid)); end $$;
create or replace view game.overview with (security_invoker=true) as select p.name, p.visits, count(m.id) matches, count(m.id) filter(where m.won) wins, round(100.0*count(m.id) filter(where m.won)/nullif(count(m.id),0)) win_pct,
 count(m.id) filter(where m.kind in ('krampus','dragon')) raids, count(m.id) filter(where m.won and m.kind in ('krampus','dragon')) raid_wins, round(coalesce(sum(m.secs),0)/60.0) minutes_played, p.created_at joined, p.last_seen, p.shards, p.krampus_at krampus_unlocked, p.shogun_shards, p.shogun_at shogun_unlocked, p.display from game.players p left join game.matches m on m.player_id=p.id group by p.id order by p.last_seen desc;
revoke all on all tables in schema game from public, anon, authenticated;
revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_display(text,text), public.sb_signup(text,text) from public, authenticated;
grant execute on function public.sb_display(text,text), public.sb_signup(text,text) to anon;
