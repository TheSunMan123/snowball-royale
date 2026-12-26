-- Snowball Royale accounts and saves. Everything lives in the private "game" schema, which the website can't read.
-- The site can only call the sb_ functions at the bottom, and each one checks the login itself.
create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;
create schema if not exists game;
revoke all on schema game from public;

create table game.players(
  id uuid primary key default gen_random_uuid(),
  name text not null,
  name_key text not null unique,
  pass text not null,                       -- bcrypt of the scrambled password the game sends
  visits int not null default 0,
  created_at timestamptz not null default now(),
  last_seen timestamptz not null default now());
create table game.sessions(
  token_hash text primary key,              -- only a fingerprint of the login token is kept
  player_id uuid not null references game.players on delete cascade,
  created_at timestamptz not null default now(),
  last_used timestamptz not null default now());
create index sessions_player on game.sessions(player_id);
create table game.matches(
  id bigint generated always as identity primary key,
  player_id uuid not null references game.players on delete cascade,
  match_id text not null,
  at timestamptz not null default now(),
  mode text not null check (mode in ('bots','online')),
  kind text not null check (kind in ('ffa','teams','krampus','dragon')),
  dif smallint check (dif between 0 and 2),
  char smallint not null check (char between 0 and 99),
  won boolean not null,
  quit boolean not null default false,
  players smallint not null check (players between 2 and 8),
  rounds smallint not null check (rounds between 1 and 250),
  hits smallint not null check (hits between 0 and 400),
  kos smallint not null check (kos between 0 and 60),
  blocks smallint not null check (blocks between 0 and 400),
  taken smallint not null check (taken between 0 and 400),
  secs int not null check (secs between 0 and 14400),
  unique(player_id, match_id),
  check ((kind in ('krampus','dragon')) = (dif is not null)));
create index matches_player_at on game.matches(player_id, at desc);
create table game.attempts(key text not null, at timestamptz not null default now());
create index attempts_key on game.attempts(key, at);

alter table game.players enable row level security;
alter table game.sessions enable row level security;
alter table game.matches enable row level security;
alter table game.attempts enable row level security;

-- helpers
create function game.sha(t text) returns text language sql immutable set search_path='' as $$ select encode(extensions.digest(t,'sha256'),'hex') $$;
create function game.ip() returns text language plpgsql stable set search_path='' as $$
declare h json; begin h := nullif(current_setting('request.headers',true),'')::json;
 return coalesce(h->>'cf-connecting-ip', split_part(h->>'x-forwarded-for',',',1), 'none'); exception when others then return 'none'; end $$;
create function game.recent(k text, span interval) returns int language sql stable set search_path='' as $$ select count(*)::int from game.attempts where key=k and at>now()-span $$;
create function game.clean(n text) returns text language sql immutable set search_path='' as $$ select btrim(regexp_replace(normalize(coalesce(n,''),NFKC),'\s+',' ','g')) $$;
create function game.open_session(pid uuid) returns text language plpgsql set search_path='' as $$
declare t text := encode(extensions.gen_random_bytes(32),'hex'); begin
 insert into game.sessions(token_hash,player_id) values(game.sha(t),pid);
 delete from game.sessions where player_id=pid and token_hash not in (select token_hash from game.sessions where player_id=pid order by last_used desc, created_at desc limit 10);
 return t; end $$;
create function game.who(tok text) returns uuid language plpgsql set search_path='' as $$
declare pid uuid; begin
 if tok is null or tok !~ '^[0-9a-f]{64}$' then return null; end if;
 update game.sessions set last_used=now() where token_hash=game.sha(tok) and last_used>now()-interval '180 days' returning player_id into pid;
 return pid; end $$;

create function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with m as (select * from game.matches where player_id=pid), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'since',p.created_at,
  'games',(select count(*) from r),'wins',(select count(*) from r where won),
  'raids',(select count(*) from b),'raidWins',(select count(*) from b where won),
  'hits',(select coalesce(sum(hits),0) from m),'kos',(select coalesce(sum(kos),0) from m),'blocks',(select coalesce(sum(blocks),0) from m),'secs',(select coalesce(sum(secs),0) from m),
  'chars',(select coalesce(json_agg(x order by x.games desc, x.wins desc, x.char),'[]') from (select char,count(*) games,count(*) filter(where won) wins from m group by char) x),
  'boss',(select coalesce(json_agg(y),'[]') from (select kind,dif,count(*) games,count(*) filter(where won) wins from b group by kind,dif) y))
 from game.players p where p.id=pid $$;

-- what the game can call
create function public.sb_signup(p_name text, p_pass text) returns json language plpgsql security definer set search_path='' as $$
declare n text := game.clean(p_name); k text := lower(n); w text := 'new|'||game.ip(); pid uuid; begin
 if char_length(n) not between 2 and 12 or n ~ '[^[:alnum:] ._''’-]' or n !~ '[[:alnum:]]' then return json_build_object('error','name'); end if;
 if k in ('you','guest','krampus','frostfang','bot','admin','host') then return json_build_object('error','taken'); end if;
 if p_pass is null or p_pass !~ '^[0-9a-f]{64}$' then return json_build_object('error','pass'); end if;
 if exists(select 1 from game.players where name_key=k) then return json_build_object('error','taken'); end if;
 if game.recent(w,interval '1 hour')>=12 then return json_build_object('error','slow'); end if;
 insert into game.attempts(key) values(w);
 insert into game.players(name,name_key,pass,visits) values(n,k,extensions.crypt(p_pass,extensions.gen_salt('bf',10)),1) on conflict(name_key) do nothing returning id into pid;
 if pid is null then return json_build_object('error','taken'); end if;
 return json_build_object('token',game.open_session(pid),'me',game.stats(pid)); end $$;

create function public.sb_login(p_name text, p_pass text) returns json language plpgsql security definer set search_path='' as $$
declare k text := lower(game.clean(left(p_name,40))); i text := game.ip(); a text := 'in|'||k||'|'||i; b text := 'in|'||i; c text := 'in|'||k; r game.players; begin
 if game.recent(a,interval '15 minutes')>=8 or game.recent(b,interval '15 minutes')>=40 or game.recent(c,interval '15 minutes')>=60 then return json_build_object('error','slow'); end if;
 select * into r from game.players where name_key=k;
 -- the same work is done for a name that doesn't exist, so the timing gives nothing away
 if extensions.crypt(coalesce(p_pass,''),coalesce(r.pass,'$2a$10$CwTycUXWue0Thq9StjUM0uJ8i5Vd5Pl7yF1Z2yq3b8uYq0nWc1n6a')) is distinct from r.pass then
  insert into game.attempts(key) values(a),(b),(c); delete from game.attempts where at<now()-interval '1 day'; return json_build_object('error','wrong'); end if;
 delete from game.attempts where key=a; update game.players set last_seen=now(),visits=visits+1 where id=r.id;
 return json_build_object('token',game.open_session(r.id),'me',game.stats(r.id)); end $$;

create function public.sb_me(p_token text, p_visit boolean default false) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); begin
 if pid is null then return json_build_object('error','login'); end if;
 update game.players set last_seen=now(),visits=visits+(case when p_visit then 1 else 0 end) where id=pid;
 return json_build_object('me',game.stats(pid)); end $$;

create function public.sb_save(p_token text, p_match json) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); mid text := left(p_match->>'id',40); begin
 if pid is null then return json_build_object('error','login'); end if;
 if mid is null or mid='' then return json_build_object('error','bad'); end if;
 if exists(select 1 from game.matches where player_id=pid and match_id=mid) then return json_build_object('me',game.stats(pid)); end if;
 if (select count(*) from game.matches where player_id=pid and at>now()-interval '1 hour')>=60 then return json_build_object('error','slow'); end if;
 begin
  insert into game.matches(player_id,match_id,mode,kind,dif,char,won,quit,players,rounds,hits,kos,blocks,taken,secs)
  values(pid,mid,p_match->>'mode',p_match->>'kind',case when p_match->>'kind' in ('krampus','dragon') then (p_match->>'dif')::smallint end,(p_match->>'char')::smallint,(p_match->>'won')::boolean and not coalesce((p_match->>'quit')::boolean,false),coalesce((p_match->>'quit')::boolean,false),
   (p_match->>'players')::smallint,(p_match->>'rounds')::smallint,(p_match->>'hits')::smallint,(p_match->>'kos')::smallint,(p_match->>'blocks')::smallint,(p_match->>'taken')::smallint,(p_match->>'secs')::int)
  on conflict(player_id,match_id) do nothing;
 exception when others then return json_build_object('error','bad'); end;
 update game.players set last_seen=now() where id=pid;
 return json_build_object('me',game.stats(pid)); end $$;

create function public.sb_logout(p_token text) returns json language plpgsql security definer set search_path='' as $$
begin delete from game.sessions where token_hash=game.sha(coalesce(p_token,'')); return json_build_object('ok',true); end $$;

create function public.sb_password(p_token text, p_old text, p_new text) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); a text; begin
 if pid is null then return json_build_object('error','login'); end if; a := 'pw|'||pid;
 if game.recent(a,interval '15 minutes')>=8 then return json_build_object('error','slow'); end if;
 if p_new is null or p_new !~ '^[0-9a-f]{64}$' then return json_build_object('error','pass'); end if;
 if not exists(select 1 from game.players where id=pid and pass=extensions.crypt(coalesce(p_old,''),pass)) then insert into game.attempts(key) values(a); return json_build_object('error','wrong'); end if;
 update game.players set pass=extensions.crypt(p_new,extensions.gen_salt('bf',10)) where id=pid;
 delete from game.sessions where player_id=pid and token_hash<>game.sha(p_token);
 return json_build_object('ok',true); end $$;

-- for the owner, in the Supabase SQL editor: select game.reset_password('Name','new password');
create function game.reset_password(p_name text, p_new text) returns text language plpgsql set search_path='' as $$
declare pid uuid; begin
 if char_length(p_new)<6 then return 'Use at least 6 characters'; end if;
 update game.players set pass=extensions.crypt(game.sha('sbroyale-pw|'||p_new),extensions.gen_salt('bf',10)) where name_key=lower(game.clean(p_name)) returning id into pid;
 if pid is null then return 'No player has that name'; end if;
 delete from game.sessions where player_id=pid; return 'Done. They need to log in again'; end $$;
-- for the owner: select * from game.overview;
create view game.overview with (security_invoker=true) as select p.name, p.visits, count(m.id) matches, count(m.id) filter(where m.won) wins, round(100.0*count(m.id) filter(where m.won)/nullif(count(m.id),0)) win_pct,
 count(m.id) filter(where m.kind in ('krampus','dragon')) raids, count(m.id) filter(where m.won and m.kind in ('krampus','dragon')) raid_wins, round(coalesce(sum(m.secs),0)/60.0) minutes_played, p.created_at joined, p.last_seen
 from game.players p left join game.matches m on m.player_id=p.id group by p.id order by p.last_seen desc;

revoke all on all tables in schema game from public, anon, authenticated;
revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_signup(text,text), public.sb_login(text,text), public.sb_me(text,boolean), public.sb_save(text,json), public.sb_logout(text), public.sb_password(text,text,text) from public, authenticated;
grant execute on function public.sb_signup(text,text), public.sb_login(text,text), public.sb_me(text,boolean), public.sb_save(text,json), public.sb_logout(text), public.sb_password(text,text,text) to anon;
