-- Adventure progress: the best stars (0 to 3) for each stage of each world, like {"woods":[3,2,1]}
alter table game.players add column story jsonb not null default '{}'::jsonb;
create or replace function game.stats(pid uuid) returns json language sql stable set search_path='' as $$
 with m as (select * from game.matches where player_id=pid), r as (select * from m where kind in ('ffa','teams')), b as (select * from m where kind in ('krampus','dragon'))
 select json_build_object(
  'name',p.name,'since',p.created_at,'shards',p.shards,'luck',p.luck,'krampus',p.krampus_at is not null,
  'shogun',json_build_object('shards',p.shogun_shards,'luck',p.shogun_luck,'owned',p.shogun_at is not null),
  'story',p.story,
  'games',(select count(*) from r),'wins',(select count(*) from r where won),
  'raids',(select count(*) from b),'raidWins',(select count(*) from b where won),
  'hits',(select coalesce(sum(hits),0) from m),'kos',(select coalesce(sum(kos),0) from m),'blocks',(select coalesce(sum(blocks),0) from m),'secs',(select coalesce(sum(secs),0) from m),
  'chars',(select coalesce(json_agg(x order by x.games desc, x.wins desc, x.char),'[]') from (select char,count(*) games,count(*) filter(where won) wins from m group by char) x),
  'boss',(select coalesce(json_agg(y),'[]') from (select kind,dif,count(*) games,count(*) filter(where won) wins from b group by kind,dif) y))
 from game.players p where p.id=pid $$;

-- keeps the better of what was saved and what was sent, stage by stage. Anything that isn't stars is ignored
create function public.sb_story(p_token text, p_story jsonb) returns json language plpgsql security definer set search_path='' as $$
declare pid uuid := game.who(p_token); w text; a jsonb; old jsonb; res jsonb; begin
 if pid is null then return json_build_object('error','login'); end if;
 if jsonb_typeof(p_story) is distinct from 'object' or length(p_story::text)>2000 then return json_build_object('error','bad'); end if;
 select story into res from game.players where id=pid for update;
 foreach w in array array['woods'] loop
  a := p_story->w; if jsonb_typeof(a) is distinct from 'array' then continue; end if;
  old := coalesce(res->w,'[]'::jsonb);
  res := jsonb_set(res,array[w],(select coalesce(jsonb_agg(x order by n),'[]'::jsonb) from (
   select n, greatest(coalesce(case when jsonb_typeof(a->n)='number' then least(3,greatest(0,floor((a->>n)::numeric)))::int end,0),coalesce((old->>n)::int,0)) x
   from generate_series(0,least(15,greatest(jsonb_array_length(a),jsonb_array_length(old)))-1) n) q));
 end loop;
 update game.players set story=res,last_seen=now() where id=pid;
 return json_build_object('me',game.stats(pid)); end $$;
revoke all on all functions in schema game from public, anon, authenticated;
revoke all on function public.sb_story(text,jsonb) from public, authenticated;
grant execute on function public.sb_story(text,jsonb) to anon;
