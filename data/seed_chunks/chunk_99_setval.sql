-- Make sure the sequence is past the seeded ids.
select setval('public.countries_id_seq', (select max(id) from public.countries));
