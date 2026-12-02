-- honey_bee was a duplicate of the Woodland Edge card bee_swarm (same card, one copy)

update game_players gp
set score_breakdown = jsonb_set(
  gp.score_breakdown,
  '{entries}',
  (
    select jsonb_agg(
      case when e->>'cardKey' = 'honey_bee' then jsonb_set(e, '{cardKey}', '"bee_swarm"') else e end
      order by i
    )
    from jsonb_array_elements(gp.score_breakdown->'entries') with ordinality as t(e, i)
  )
)
where gp.score_breakdown->'entries' @> '[{"cardKey": "honey_bee"}]';

update game_players gp
set score_breakdown = jsonb_set(
  jsonb_set(
    gp.score_breakdown #- '{input,cardCounts,honey_bee}' #- '{input,cardMetadata,honey_bee}',
    '{input,cardCounts,bee_swarm}', to_jsonb(s.n)
  ),
  '{input,cardMetadata,bee_swarm}', jsonb_build_object('count', s.n)
)
from (
  select id,
    coalesce((score_breakdown #>> '{input,cardCounts,bee_swarm}')::int, 0)
    + coalesce((score_breakdown #>> '{input,cardCounts,honey_bee}')::int, 0) as n
  from game_players
  where score_breakdown #> '{input,cardCounts}' ? 'honey_bee'
) s
where gp.id = s.id;
