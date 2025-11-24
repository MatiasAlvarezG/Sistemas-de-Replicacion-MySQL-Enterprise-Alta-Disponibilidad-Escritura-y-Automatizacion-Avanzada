-- No modificar el script, el mismo se encarga ejecutar_proyecto.sh (para topología maestro-maestro ó circular). Cualquier cambio puede generar fallas.
CHANGE REPLICATION SOURCE TO
  SOURCE_HOST='',
  SOURCE_PORT=3306,
  SOURCE_USER='rep_user',
  SOURCE_PASSWORD='rep_user_P4ssW0Rd.',
  SOURCE_AUTO_POSITION=1,
  GET_SOURCE_PUBLIC_KEY=1
  FOR CHANNEL ;

