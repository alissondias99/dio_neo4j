CREATE 
  // Usuários
  (ana:User {name: 'Ana', id: 'u1'}),
  (bruno:User {name: 'Bruno', id: 'u2'}),
  (carlos:User {name: 'Carlos', id: 'u3'}),
  (dani:User {name: 'Dani', id: 'u4'}),
  (edu:User {name: 'Edu', id: 'u5'}),

  // Tópicos (Comunidades)
  (t_tech:Topic {name: 'Tecnologia'}),
  (t_neo4j:Topic {name: 'Neo4j'}),
  (t_cook:Topic {name: 'Culinária'}),

  // Conteúdos
  (p1:Content {title: 'Como usar Grafos', type: 'Artigo'}),
  (p2:Content {title: 'Receita de Bolo', type: 'Video'}),
  (p3:Content {title: 'O futuro da IA', type: 'Artigo'}),
  (p4:Content {title: 'Query Tuning', type: 'Dica'}),

  // Autoria
  (ana)-[:POSTED {date: date('2023-10-01')}]->(p1),
  (ana)-[:POSTED {date: date('2023-10-02')}]->(p3),
  (bruno)-[:POSTED {date: date('2023-10-03')}]->(p2),
  (edu)-[:POSTED {date: date('2023-10-05')}]->(p4),

  // Categorização (Tags)
  (p1)-[:TAGGED_WITH]->(t_tech),
  (p1)-[:TAGGED_WITH]->(t_neo4j),
  (p3)-[:TAGGED_WITH]->(t_tech),
  (p4)-[:TAGGED_WITH]->(t_neo4j),
  (p2)-[:TAGGED_WITH]->(t_cook),

  // Interações (Likes e Comentários)
  (carlos)-[:LIKED]->(p1),
  (dani)-[:LIKED]->(p1),
  (edu)-[:LIKED]->(p1),
  (bruno)-[:COMMENTED_ON {text: 'Ótimo post!'}]->(p1),
  
  (ana)-[:LIKED]->(p2), // Ana gosta de culinária também
  (dani)-[:LIKED]->(p2),
  
  (carlos)-[:LIKED]->(p3),
  (carlos)-[:COMMENTED_ON]->(p3),
  
  (dani)-[:LIKED]->(p4),
  (ana)-[:LIKED]->(p4),

  // Grafo Social (Quem segue quem)
  (carlos)-[:FOLLOWS]->(ana),
  (dani)-[:FOLLOWS]->(ana),
  (edu)-[:FOLLOWS]->(ana),
  (ana)-[:FOLLOWS]->(bruno)

 // Esta query não conta apenas likes. Ela atribui pesos: um comentário vale 5 pontos, um like vale 1 ponto. 
 // Isso ajuda a encontrar conteúdo com engajamento real.  
 MATCH (c:Content)<-[r:LIKED|COMMENTED_ON]-(u:User)
WITH c, type(r) AS interactionType
RETURN c.title AS Conteudo,
       count(interactionType) AS Total_Interacoes,
       sum(CASE interactionType 
           WHEN 'COMMENTED_ON' THEN 5 
           WHEN 'LIKED' THEN 1 
           ELSE 0 END) AS Score_Popularidade
ORDER BY Score_Popularidade DESC

// Esta query descobre quem são os usuários mais engajados em um tópico específico (ex: Neo4j), mesmo que eles não tenham postado nada sobre isso, apenas interagido.

MATCH (t:Topic {name: 'Neo4j'})<-[:TAGGED_WITH]-(c:Content)<-[:LIKED|COMMENTED_ON]-(u:User)
RETURN t.name AS Comunidade,
       u.name AS Usuario_Interessado,
       count(c) AS Qtd_Interacoes
ORDER BY Qtd_Interacoes DESC

// Recomendação Social (Filtro Colaborativo)

MATCH (eu:User {name: 'Carlos'})-[:LIKED]->(post_que_eu_curti:Content)
MATCH (post_que_eu_curti)<-[:LIKED]-(outra_pessoa:User)
MATCH (outra_pessoa)-[:LIKED]->(recomendacao:Content)
WHERE NOT (eu)-[:LIKED]->(recomendacao) AND recomendacao <> post_que_eu_curti
RETURN recomendacao.title AS Recomendacao,
       count(outra_pessoa) AS Forca_da_Recomendacao,
       collect(outra_pessoa.name) AS Quem_Validou
ORDER BY Forca_da_Recomendacao DESC

// Influenciadores da Comunidade

MATCH (autor:User)-[:POSTED]->(c:Content)-[:TAGGED_WITH]->(t:Topic {name: 'Tecnologia'})
OPTIONAL MATCH (autor)<-[:FOLLOWS]-(seguidor:User)
RETURN autor.name AS Influenciador,
       count(DISTINCT c) AS Posts_no_Topico,
       count(DISTINCT seguidor) AS Total_Seguidores
ORDER BY Posts_no_Topico DESC