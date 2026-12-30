-- =============================================================
-- Seed da demo Comanda FH (schema comanda, projeto do Ponto)
-- Idempotente: se a empresa demo ja existe, nao duplica.
-- O dono e ligado ao usuario fabricioaalves2000@gmail.com se
-- ele existir no Authentication deste projeto.
-- =============================================================

do $$
declare
  v_emp uuid;
  v_user uuid;
  v_cat_porcoes uuid;
  v_cat_bebidas uuid;
  v_cat_lanches uuid;
begin
  select id into v_emp from comanda.empresas where nome = 'Espetaria Demo FH' limit 1;
  if v_emp is not null then
    raise notice 'Empresa demo ja existe: %', v_emp;
    return;
  end if;

  insert into comanda.empresas (nome, usa_quilo, preco_quilo, multa_comanda, taxa_servico, garcom_lanca)
  values ('Espetaria Demo FH', false, 0, 20, 10, true)
  returning id into v_emp;

  -- dono: liga ao login do Fabricio neste projeto, se existir
  select id into v_user from auth.users where email = 'fabricioaalves2000@gmail.com' limit 1;
  if v_user is not null then
    insert into comanda.usuarios_empresa (user_id, empresa_id, papel, nome)
    values (v_user, v_emp, 'dono', 'Fabricio')
    on conflict (user_id) do nothing;
  else
    raise notice 'Usuario fabricioaalves2000@gmail.com nao existe neste projeto; dono nao ligado.';
  end if;

  insert into comanda.categorias (empresa_id, nome, ordem) values (v_emp, 'Porções', 1) returning id into v_cat_porcoes;
  insert into comanda.categorias (empresa_id, nome, ordem) values (v_emp, 'Lanches', 2) returning id into v_cat_lanches;
  insert into comanda.categorias (empresa_id, nome, ordem) values (v_emp, 'Bebidas', 3) returning id into v_cat_bebidas;

  insert into comanda.produtos (empresa_id, categoria_id, nome, descricao, preco, setor, ordem) values
    (v_emp, v_cat_porcoes, 'Porção de fritas', 'Batata frita crocante com cheddar e bacon', 34.90, 'cozinha', 1),
    (v_emp, v_cat_porcoes, 'Espetinho de carne', 'Acompanha farofa e vinagrete', 12.00, 'cozinha', 2),
    (v_emp, v_cat_porcoes, 'Espetinho de frango', 'Acompanha farofa e vinagrete', 11.00, 'cozinha', 3),
    (v_emp, v_cat_lanches, 'X-Burger da casa', 'Hambúrguer 180g, queijo, alface e molho especial', 28.90, 'cozinha', 1),
    (v_emp, v_cat_lanches, 'X-Salada', 'Hambúrguer, queijo, salada fresca', 24.90, 'cozinha', 2),
    (v_emp, v_cat_bebidas, 'Refrigerante lata', '350ml gelado', 6.00, 'balcao', 1),
    (v_emp, v_cat_bebidas, 'Suco natural', 'Laranja ou maracujá, 400ml', 10.00, 'balcao', 2),
    (v_emp, v_cat_bebidas, 'Água mineral', '500ml com ou sem gás', 4.00, 'balcao', 3);

  insert into comanda.mesas (empresa_id, numero)
  select v_emp, n from generate_series(1, 10) as n;

  insert into comanda.comandas (empresa_id, numero, codigo, senha)
  select v_emp, n, 'demo-comanda-' || n, lpad((100 + n)::text, 3, '0')
  from generate_series(1, 20) as n;

  raise notice 'Empresa demo criada: %', v_emp;
end $$;

select
  (select count(*) from comanda.empresas) as empresas,
  (select count(*) from comanda.usuarios_empresa) as usuarios,
  (select count(*) from comanda.produtos) as produtos,
  (select count(*) from comanda.mesas) as mesas,
  (select count(*) from comanda.comandas) as comandas;
