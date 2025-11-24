-- Script DDL necesario para la creación de las tablas.
use proyecto_matias_alvarez;

CREATE TABLE roles(
    IdRol INT PRIMARY KEY,
    Rol VARCHAR(255) UNIQUE
);

CREATE TABLE usuarios(
    IdUsuario INT PRIMARY KEY AUTO_INCREMENT,
    Nombre VARCHAR(255),
    Apellido VARCHAR(255),
    IdRol_Usuario INT,
    Tipo_Usuario ENUM('Activo', 'No-Activo') NOT NULL,
    Fecha_Alta TIMESTAMP NOT NULL,
    Fecha_Baja TIMESTAMP DEFAULT NULL,
    FOREIGN KEY (IdRol_Usuario) REFERENCES roles(IdRol)
);

