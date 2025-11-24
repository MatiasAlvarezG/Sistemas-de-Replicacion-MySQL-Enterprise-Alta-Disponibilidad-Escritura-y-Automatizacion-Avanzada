-- Script inicial de inserción minima de datos en las tablas roles y usuarios. 
use proyecto_matias_alvarez;

INSERT INTO roles(IdRol, rol) VALUES (1, 'Data Engineer'),(2, 'Data Analyst'),(3, 'Data Scientist'), (4, 'Architect'), (5, 'Team Lead');

INSERT INTO usuarios (Nombre, Apellido, IdRol_Usuario, Tipo_Usuario,Fecha_Alta, Fecha_Baja) VALUES
  ('Matias', 'Alvarez', 1, 'Activo', NOW(), NULL ),
  ('Juan', 'Perez', 4, 'Activo', '2025-01-15', NULL ),
  ('Jhon', 'Doe', 2, 'No-Activo', '2023-10-27', '2025-01-01' );