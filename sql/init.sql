-- Opcional: referência de tabela caso queira criar manualmente no Postgres
CREATE TABLE IF NOT EXISTS ordens (
  id SERIAL PRIMARY KEY,
  cliente TEXT NOT NULL,
  veiculo TEXT NOT NULL,
  servico TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'Aberto',
  datacriacao TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
