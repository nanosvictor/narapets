from pathlib import Path
import pandas as pd

BASE_DIR = Path(".")

canal = pd.read_csv(BASE_DIR / "narapet_dim_canal.csv")
cliente = pd.read_csv(BASE_DIR / "narapet_dim_cliente.csv")
produto = pd.read_csv(BASE_DIR / "narapet_dim_produto.csv")
fato = pd.read_csv(BASE_DIR / "narapet_fato_vendas.csv")

for nome, tabela in [
    ("Canal", canal),
    ("Cliente", cliente),
    ("Produto", produto),
    ("Fato_Vendas", fato),
]:
  print(f"=== {nome} ===")
  print("Linhas e colunas:", tabela.shape)
  print("Valores nulos:\n", tabela.isnull().sum())
  print(tabela.head(3))
  print("-" * 40)

  from pathlib import Path
import pandas as pd

BASE_DIR = Path(".")

canal = pd.read_csv(BASE_DIR / "narapet_dim_canal.csv")
cliente = pd.read_csv(BASE_DIR / "narapet_dim_cliente.csv")
produto = pd.read_csv(BASE_DIR / "narapet_dim_produto.csv")
fato = pd.read_csv(BASE_DIR / "narapet_fato_vendas.csv")

# 1. Conversão de datas
fato["data_venda"] = pd.to_datetime(fato["data_venda"])
cliente["data_cadastro"] = pd.to_datetime(cliente["data_cadastro"])

# 2. Junção das tabelas (modelo estrela -> tabela analítica)
df = (
    fato.merge(canal, on="id_canal", how="left")
    .merge(produto, on="id_produto", how="left")
    .merge(cliente, on="id_cliente", how="left")
)

# 3. Colunas derivadas
df["ano"] = df["data_venda"].dt.year
df["ano_mes"] = df["data_venda"].dt.to_period("M").astype(str)
df["nota_baixa"] = (df["nota_avaliacao"] <= 2).astype(int)

print("Base consolidada:", df.shape)
print("Período das vendas:", df["data_venda"].min().date(), "até", df["data_venda"].max().date())
print("Canais únicos:", df["nome_canal"].unique())
print("Tipos de cliente:", df["tipo_cliente"].value_counts().to_dict())

import numpy as np


def iqr(s):
  return np.percentile(s, 75) - np.percentile(s, 25)


q1_canal = (
    df.groupby("nome_canal")["valor_total"]
    .agg(
        itens="count",
        receita="sum",
        media="mean",
        mediana="median",
        iqr=iqr,
    )
    .round(2)
)

q1_categoria = (
    df.groupby("categoria")["valor_total"]
    .agg(
        itens="count",
        receita="sum",
        media="mean",
        mediana="median",
        iqr=iqr,
    )
    .round(2)
)

print("\n=== PERGUNTA 1: POR CANAL ===")
print(q1_canal)

print("\n=== PERGUNTA 1: POR CATEGORIA ===")
print(q1_categoria)

# --- PERGUNTA 2: COMPRAS FORA DO PADRAO ---
q25 = np.percentile(df["valor_total"], 25)
q75 = np.percentile(df["valor_total"], 75)
limite_iqr = q75 + 1.5 * (q75 - q25)
p99 = np.percentile(df["valor_total"], 99)

df["acima_iqr"] = df["valor_total"] > limite_iqr
df["acima_p99"] = df["valor_total"] > p99

print(f"\n=== PERGUNTA 2: LIMITES (Limite IQR: R$ {limite_iqr:.2f} | P99: R$ {p99:.2f}) ===")
q2_cliente = df.groupby("tipo_cliente").agg(
    itens=("id_venda", "count"),
    receita=("valor_total", "sum"),
    media=("valor_total", "mean"),
    mediana=("valor_total", "median"),
    qtd_acima_p99=("acima_p99", "sum"),
).round(2)
print(q2_cliente)

print("\nTop categorias e canais em compras > P99:")
print(
    df[df["acima_p99"]]
    .groupby(["categoria", "nome_canal"])
    .agg(itens=("id_venda", "count"), receita=("valor_total", "sum"), qtd_media=("quantidade", "mean"))
    .sort_values("itens", ascending=False)
    .head(8)
    .round(2)
)