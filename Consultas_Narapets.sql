USE narapets;

SELECT * FROM vendas;











-- O ticket médio descreve bem o que um cliente típico gasta em cada canal e em cada categoria?

		# média por tipo de cliente geral
        # 60.55
SELECT 
	ROUND(AVG(valor_total),2) AS media,
    ROUND(STD(valor_total),2) AS desvio_padrao
FROM vendas;


SELECT 
    c.nome_canal, 
    p.categoria,
    COUNT(v.valor_total) AS qtd_vendas,
    ROUND(MIN(v.valor_total), 2) AS minimo,
    ROUND(AVG(v.valor_total), 2) AS ticket_medio,
    ROUND(MAX(v.valor_total), 2) AS maximo,
    ROUND(STDDEV(v.valor_total), 2) AS desvio_padrao
FROM vendas v
JOIN canal c ON v.id_canal = c.id_canal
JOIN produto p ON v.id_produto = p.id_produto
GROUP BY c.nome_canal, p.categoria;


# retorna adaptação da tabela feita no python
/*
WITH geral AS (
    SELECT AVG(valor_total) AS media_geral
    FROM vendas
)

-- Passo 2: Faz o agrupamento normal e usa o nome "media_geral" na conta
SELECT 
    c.nome_canal, 
    p.categoria,
    COUNT(v.valor_total) AS qtd_vendas,
    ROUND(SUM(v.valor_total), 2) AS total,
    ROUND(MIN(v.valor_total), 2) AS minimo,
    ROUND(AVG(v.valor_total), 2) AS ticket_medio,
    ROUND(MAX(v.valor_total), 2) AS maximo,
    ROUND(STDDEV(v.valor_total), 2) AS desvio_padrao,
    ROUND(((AVG(v.valor_total) - g.media_geral) / g.media_geral) * 100, 2) AS vs_media_geral_pct
FROM vendas v
JOIN canal c ON v.id_canal = c.id_canal
JOIN produto p ON v.id_produto = p.id_produto
CROSS JOIN geral g
GROUP BY c.nome_canal, p.categoria, g.media_geral;
*/

















-- Há compras que fogem do padrão? Quem faz, em quais categorias, e isso representa risco,
-- oportunidade ou apenas um tipo de cliente diferente?

	#60.55
    #Ração + saude
    # criador + abrigo
    



SELECT 
	cc.tipo_cliente AS cliente , 
    p.categoria,
    COUNT(v.valor_total) AS qtd_vendas,
	ROUND(SUM(v.valor_total), 2) AS total,
    ROUND(MIN(v.valor_total), 2) AS minimo,
    ROUND(AVG(v.valor_total), 2) AS ticket_medio,
    ROUND(MAX(v.valor_total), 2) AS maximo
FROM vendas v
JOIN clientes cc ON v.id_cliente = cc.id_cliente
JOIN produto p ON v.id_produto = p.id_produto
GROUP BY cc.tipo_cliente, p.categoria;




























-- O comportamento de compra e a experiência do cliente são previsíveis em todos os canais, ou
-- algum deles é mais instável que os outros?
# previsibilidade + dado temporal


SELECT 
	YEAR(v.data_venda) AS ano,
    MONTHNAME(v.data_venda) AS mes,
    c.nome_canal AS canal,
    COUNT(v.valor_total) AS qntd_vendas,
    AVG(v.valor_total) AS ticket_medio,
    AVG(v.nota_avaliacao) AS avaliacao
FROM vendas v
JOIN canal c ON c.id_canal = v.id_canal
WHERE MONTH(v.data_venda) = 1
GROUP BY YEAR(v.data_venda), MONTHNAME(v.data_venda), c.nome_canal
ORDER BY MONTH(v.data_venda);


SELECT 
	MONTHNAME(v.data_venda) AS mes,
    c.nome_canal AS canal,
    COUNT(v.valor_total) AS qntd_vendas,
    AVG(v.valor_total) AS ticket_medio,
    AVG(v.nota_avaliacao) AS avaliacao    
FROM vendas v
JOIN canal c ON c.id_canal = v.id_canal
WHERE YEAR(v.data_venda) = 2025
GROUP BY MONTHNAME(v.data_venda), c.nome_canal
ORDER BY MONTH(v.data_venda);



















-- O que a empresa investe em descontos e em entrega aparece em mais vendas e em clientes mais
-- satisfeitos?

#existem três motivos práticos pelos quais juntar prazo e desconto na mesma tabela de agrupamento 
# costuma atrapalhar a análise inicial:
#        fragmentação da amostra,
#                              ruído estatístico e 
#                                               dificuldade de leitura

SELECT nota_avaliacao, SUM(conta)
FROM (
SELECT v.nota_avaliacao, v.prazo_entrega_dias, v.desconto_pct, AVG(v.valor_total) AS media, SUM(v.valor_total) AS soma, COUNT(v.valor_total) AS conta
FROM vendas v
GROUP BY v.nota_avaliacao, v.prazo_entrega_dias, v.desconto_pct 
ORDER BY v.nota_avaliacao,v.prazo_entrega_dias
) AS dscnt_agr
GROUP BY nota_avaliacao
ORDER BY nota_avaliacao;


#dscnt > 20% fica inversamente proporcinal à (media_satisfacao e qntd_vends)
SELECT 
    desconto_pct,
    COUNT(valor_total) AS qtd_vendas,
    SUM(valor_total) AS receita_total,
    ROUND(AVG(nota_avaliacao), 2) AS media_satisfacao
FROM vendas 
GROUP BY desconto_pct
ORDER BY desconto_pct;

#przo entrega > 9 dias fica inversamente proporcinal à (media_satisfacao e qntd_vends)
SELECT 
    prazo_entrega_dias,
    COUNT(valor_total) AS qtd_vendas,
    SUM(valor_total) AS receita_total,
    ROUND(AVG(nota_avaliacao), 2) AS media_satisfacao
FROM vendas 
GROUP BY prazo_entrega_dias
ORDER BY prazo_entrega_dias;

# não incluir no final #
SELECT 
    CASE 
        WHEN prazo_entrega_dias <= 3 THEN 'Rápida (até 3d)'
        WHEN prazo_entrega_dias <= 8 THEN 'Média (4-8d)'
        ELSE 'Lenta (9d+)'
    END AS faixa_prazo,
    
    CASE 
        WHEN desconto_pct = 0 THEN 'Sem desconto'
        WHEN desconto_pct <= 15 THEN 'até 15%'
        ELSE 'Acima de 15%'
    END AS faixa_desconto,
    
    COUNT(valor_total) AS qtd_vendas,
    SUM(valor_total) AS receita_total,
    ROUND(AVG(nota_avaliacao),2) AS media_satisfacao

FROM vendas
GROUP BY faixa_prazo, faixa_desconto
ORDER BY faixa_prazo DESC, faixa_desconto DESC;

# porque uma matriz 3x3?? 
# o tamanho já é o suficiente pra quantidade de dados tratados
# cada cenário acumula um volume grande, facilitando a leitura

























-- Olhando cada período contra o mesmo período do ano anterior, onde a NaraPet está de fato
-- crescendo e onde está perdendo espaço, mesmo que o total pareça saudável?
#

SELECT 
	MONTHNAME(v.data_venda) AS mes,
    c.nome_canal AS canal,
    COUNT(v.valor_total) AS qntd_vendas,
    AVG(v.valor_total) AS ticket_medio,
    AVG(v.nota_avaliacao) AS avaliacao    
FROM vendas v
JOIN canal c ON c.id_canal = v.id_canal
WHERE YEAR(v.data_venda) = 2025
GROUP BY MONTHNAME(v.data_venda), c.nome_canal
ORDER BY MONTH(v.data_venda);

SELECT 
	MONTHNAME(v.data_venda) AS mes,
    c.nome_canal AS canal,
    COUNT(v.valor_total) AS qntd_vendas,
    AVG(v.valor_total) AS ticket_medio,
    AVG(v.nota_avaliacao) AS avaliacao    
FROM vendas v
JOIN canal c ON c.id_canal = v.id_canal
WHERE YEAR(v.data_venda) = 2024
GROUP BY MONTHNAME(v.data_venda), c.nome_canal
ORDER BY MONTH(v.data_venda);
