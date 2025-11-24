-- No modifique este script, el mismo se encarga ./ejecutar_proyecto.sh. Cualquier cambio hará que no funcione.
CHANGE REPLICATION SOURCE TO
  SOURCE_HOST='mysql_master_1',
  SOURCE_PORT=3306,
  SOURCE_USER='rep_user',
  SOURCE_PASSWORD='rep_user_P4ssW0Rd.',
  SOURCE_LOG_FILE=,
  SOURCE_LOG_POS=,
  GET_SOURCE_PUBLIC_KEY=1;
