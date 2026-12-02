CREATE DATABASE IF NOT EXISTS nexus;
USE nexus;


CREATE TABLE if not exists usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  senha_hash VARCHAR(255) NOT NULL
);


CREATE TABLE if not exists jogos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  categoria varchar(55) NOT NULL,
  descricao varchar(255) not null,
  preco DECIMAL(8,2) NOT NULL,
  imagem VARCHAR(255),
  imagem_fundo varchar(255)
);

CREATE TABLE if not exists pedidos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  jogo_id INT NOT NULL,
  status ENUM('carrinho', 'comprado') NOT NULL DEFAULT 'carrinho',
  data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (usuario_id, jogo_id),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
  FOREIGN KEY (jogo_id) REFERENCES jogos(id)
);

insert into jogos (nome, categoria, descricao, preco, imagem) values
("Grand Theft Auto VI", "Ação / Mundo Aberto", "Explore as ruas vibrantes de Vice City e o estado de Leonida em uma história cheia de ação e adrenalina", 549.99, "./images/Gta6.png"),
("Red Dead Redemption 2", "Ação / Aventura", "Viva a jornada épica de Arthur Morgan e da gangue Van der Linde pelo coração implacável do Velho Oeste", 249.99, "./images/Red_dead.png"),
("Expedition 33", "RPG", "Lidere a Expedição 33 em combates por turnos dinâmicos para impedir que a Artífice pinte a morte mais uma vez", 229.99, "./images/Expedition.png"),
("Black Myth: Wukong", "RPG de Ação", "Encare desafios inspirados na mitologia chinesa como o Predestinado e domine técnicas lendárias com seu bastão.", 259.99, "./images/wukong.avif"),
("Resident Evil 4", "Terror / Ação", "Sobreviva a um vilarejo sombrio na pele do agente Leon Kennedy em uma missão intensa para resgatar a filha do president.", 139.99, "./images/r4.webp"),
("EAFC 27", "Esporte", "Entre em campo com os maiores clubes, ligas e estrelas do futebol mundial em partidas ultra-realistas", 259.99, "./images/fc27.webp"),
("Dragon Ball Z: Kakarot", "RPG de Ação", "Reviva as batalhas mais icônicas de Goku, explore mundos abertos e evolua seus poderes ao longo da saga Z", 119.99, "./images/dragonball.avif"),
("LEGO Batman", "Ação / Aventura", "Proteja Gotham City no estilo de LEGO, enfrentando vilões clássicos sozinho ou em modo cooperativo", 149.99, "./images/LegoBatman.jpg");

SET SQL_SAFE_UPDATES = 0;
update jogos set imagem = "./images/cardgta6.webp", imagem_fundo = "./images/Gta6.png" where id = 1;
update jogos set imagem = "./images/cardred2.webp", imagem_fundo = "./images/Red_dead.png" where id = 2;
update jogos set imagem = "./images/wukongcard.avif", imagem_fundo = "./images/wukong.avif" where id = 4;
update jogos set imagem = "./images/cardr4.avif", imagem_fundo = "./images/r4.webp" where id = 5;

select * from jogos;

select * from pedidos;

drop database nexus;



