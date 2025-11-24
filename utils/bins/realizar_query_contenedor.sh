#!/bin/bash
# realizar_query_contenedor.sh

# ARGs $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]

realizar_query_contenedor(){
  docker exec -ti "$SERVICIO" bash -c "MYSQL_PWD='Mysql_p4ssw0rd2025' /usr/bin/mysql -u root -e '$ACCION'"
  $DIR_BINS/verificar_salida.sh "$?" "$SERVICIO" "$THROW_EXIT_ON_FAILURE" "$STDOUT_PREFIX" # $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX
}


SERVICIO=$1
ACCION=$2
THROW_EXIT_ON_FAILURE=$3 
STDOUT_PREFIX=$4

if [[ -z $SERVICIO ]] || [[ -z $ACCION ]]; then
  echo "ERROR ::: Debe pasar el nombre del servicio a realizar la acción y/o debe pasar la acción a realizar!"
  exit 1
fi

DIR_BINS=$(dirname "$(realpath "$0")")
realizar_query_contenedor 
exit 0
