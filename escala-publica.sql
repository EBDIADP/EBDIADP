-- Atualiza public.escala_publica() para mostrar cada professor nas turmas
-- atribuídas em turmasProfessor, não na turma em que está cadastrado como aluno.
-- A opção semProf afeta apenas títulos dos alunos; ela não deve ocultar
-- professores atribuídos à turma no organograma público.
-- Para registros antigos sem esse campo, usa as turmas onde há aulas agendadas
-- para o professor até que o cadastro de turmas de ensino seja preenchido.

create or replace function public.escala_publica()
 returns jsonb
 language sql
 stable
 security definer
 set search_path to ''
as $function$
  with pessoas as (
    select x.id as turma_cadastro_id,
           a->>'id' as id,
           (case when coalesce(a->>'titulo','') not in ('','Membro') then (a->>'titulo')||' ' else '' end)||(a->>'nome') as nome,
           coalesce((a->>'professor')::boolean,false) as professor,
           a->'turmasProfessor' as turmas_ensino
    from public.turmas x
    cross join lateral jsonb_array_elements(case when jsonb_typeof(x.dados->'alunos')='array' then x.dados->'alunos' else '[]'::jsonb end) a
    where coalesce((a->>'arq')::boolean,false)=false and coalesce((a->>'ativo')::boolean,true)
  )
  select jsonb_build_object(
    'turmas', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', t.id,
        'nome', coalesce(t.dados->>'nome','Turma'),
        'lider1', (select p.nome from pessoas p where p.id = t.dados->>'lider1' limit 1),
        'lider2', (select p.nome from pessoas p where p.id = t.dados->>'lider2' limit 1),
        'sec1',   (select p.nome from pessoas p where p.id = t.dados->>'sec1' limit 1),
        'sec2',   (select p.nome from pessoas p where p.id = t.dados->>'sec2' limit 1),
        'professores', coalesce((
          select jsonb_agg(distinct p.nome order by p.nome)
          from pessoas p
          where p.professor and
            case
              when jsonb_typeof(p.turmas_ensino)='array' then p.turmas_ensino ? t.id
              else exists (
                select 1 from public.aulas ag
                where ag.dados->>'prof'=p.nome and ag.dados->>'turma'=t.id
              )
            end
        ),'[]'::jsonb)
      ) order by t.id) from public.turmas t), '[]'::jsonb),
    'aulas', coalesce((
      select jsonb_agg(jsonb_build_object(
        'data', a.dados->>'data', 'turma', a.dados->>'turma',
        'prof', nullif(a.dados->>'prof',''), 'tema', coalesce(a.dados->>'tema',''), 'topicos', coalesce(a.dados->>'topicos',''))
        order by a.dados->>'data')
      from public.aulas a
      where (a.dados->>'data') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        and (a.dados->>'data')::date >= (now() at time zone 'America/Sao_Paulo')::date - 120), '[]'::jsonb)
  );
$function$;
