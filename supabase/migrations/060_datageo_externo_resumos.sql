-- Migration 060: usuário externo do DataGeo lê os resumos suprimidos.
--
-- Regra do Avner (2026-12-13): o externo vê tudo que não for dado pessoal,
-- inclusive os resumos agregados das bases restritas; registros individuais
-- seguem privados. O datageo-command grava esses resumos (ficha municipal,
-- supressão de célula pequena, sem bloco que soma a total) em externo/ no
-- bucket datageo-privado (scripts/build_resumos_externos.mjs).
--
-- A policy da 051 (datageo_privado_read: só interno lê o bucket) fica igual.
-- Esta policy nova só soma, para o externo, a leitura da pasta externo/.
-- Policies de select se combinam por OR: o interno segue lendo tudo; o
-- externo lê externo/ e nada mais.

drop policy if exists datageo_privado_externo_read on storage.objects;
create policy datageo_privado_externo_read on storage.objects
  for select to authenticated
  using (
    bucket_id = 'datageo-privado'
    and (storage.foldername(name))[1] = 'externo'
    and (select public.is_datageo())
    and (select public.is_datageo_externo())
  );
