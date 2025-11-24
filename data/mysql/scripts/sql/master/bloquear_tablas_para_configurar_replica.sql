-- [DESPRECIADO] 
-- La documentación de MySQL Propone bloquear las tablas para configurar las topologías y luego desbloquearlas e iniciar las replicas.
-- Se puede obviar este paso porque no se contiene información en la base de datos previamente.

FLUSH TABLES WITH READ LOCK;