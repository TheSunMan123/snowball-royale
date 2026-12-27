-- Mjolnir can be lent to a player before his raid exists. It's a loan, not an unlock: no shards, and it can be switched off
alter table game.players add mjolnir_loan boolean not null default false;

create or replace function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with m as (select * from game.matches where player_id=pid), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'display',p.display,'since',p.created_at,'shards',p.shards,'luck',p.luck,'krampus',p.krampus_at is not null,
  'shogun',json_build_object('shards',p.shogun_shards,'luck',p.shogun_luck,'owned',p.shogun_at is not null),
  'mjolnir',json_build_object('shards',0,'luck',0,'owned',p.mjolnir_loan,'loan',p.mjolnir_loan),
  'story',p.story,
  'games',(select count(*) from r),'wins',(select count(*) from r where won),
  'raids',(select count(*) from b),'raidWins',(select count(*) from b where won),
  'hits',(select coalesce(sum(hits),0) from m),'kos',(select coalesce(sum(kos),0) from m),'blocks',(select coalesce(sum(blocks),0) from m),'secs',(select coalesce(sum(secs),0) from m),
  'chars',(select coalesce(json_agg(x order by x.games desc, x.wins desc, x.char),'[]') from (select char,count(*) games,count(*) filter(where won) wins from m group by char) x),
  'boss',(select coalesce(json_agg(y),'[]') from (select kind,dif,count(*) games,count(*) filter(where won) wins from b group by kind,dif) y))
 from game.players p where p.id=pid $$;

create or replace function public.sb_owns(p_ticket text) returns json language sql stable security definer set search_path='' as $$
 select json_build_object('krampus',coalesce(bool_or(p.krampus_at is not null),false),'shogun',coalesce(bool_or(p.shogun_at is not null),false),'mjolnir',coalesce(bool_or(p.mjolnir_loan),false)) from game.sessions s join game.players p on p.id=s.player_id where s.ticket=p_ticket and s.ticket_at>now()-interval '15 minutes' $$;

-- for the owner: select game.lend_mjolnir('Name',true); lends him, and false takes him back
create function game.lend_mjolnir(p_name text, p_on boolean) returns text language plpgsql set search_path='' as $$
declare r game.players; begin
 update game.players set mjolnir_loan=p_on where name_key=lower(game.clean(p_name)) returning * into r;
 if r.id is null then return 'No player has that name'; end if; return r.name||case when p_on then ' can play Mjolnir' else ' no longer has Mjolnir' end; end $$;

revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_owns(text) from public, authenticated;
grant execute on function public.sb_owns(text) to anon;
