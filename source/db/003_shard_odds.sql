-- Shard odds lowered a little: 15% on Easy, 25% on Normal, 75% on Nightmare. With the same rule as before (certain once the
-- chances add up to 1.5), the next shard takes at most 10, 6 or 2 wins
create or replace function game.odds(d int) returns numeric language sql immutable set search_path='' as $$ select (array[0.15,0.25,0.75])[d+1] $$;
revoke all on function game.odds(int) from public, anon, authenticated;
