
CREATE DATABASE IF NOT EXISTS nexus;
USE nexus;


CREATE TABLE usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  senha_hash VARCHAR(255) NOT NULL
);


CREATE TABLE jogos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  preco DECIMAL(8,2) NOT NULL,
  imagem VARCHAR(255)
);

CREATE TABLE pedidos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  jogo_id INT NOT NULL,
  status ENUM('carrinho', 'comprado') NOT NULL DEFAULT 'carrinho',
  data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
  FOREIGN KEY (jogo_id) REFERENCES jogos(id)
);

CREATE TABLE Biblioteca(
  id int AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  jogo_id INT NOT NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
  FOREIGN KEY (jogo_id) REFERENCES jogos(id)
);
INSERT INTO jogos (nome, preco, imagem) VALUES
('Grand Theft Auto VI', 349.90, 'cardgta6.webp'),
('Red Dead Redemption 2', 249.90, 'cardred2.webp'),
('Clair Obscur: Expedition 33', 249.90, 'Expedition.png'),
('LEGO Batman: Legacy of the Dark Knight', 299.90, 'LegoBatman.jpg'),
('Super Mario Bros. Wonder', 299.90, 'Mario.png'),
('The Legend of Zelda: Tears of the Kingdom', 349.90, 'Zelda.png');