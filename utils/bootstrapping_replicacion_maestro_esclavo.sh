#!/bin/bash

# bootstrapping_replicacion_maestro_esclavo.sh
# ARG $STDOUT_PREFIX

iniciar_replica(){
  # Iniciando replica
  for ((i=1;i<=$MAX_SLAVE;i++)); 
  do
    servicio="${SERVICES_NAME_SLAVE}${i}"
    $DIR_BINS/realizar_query_contenedor.sh "$servicio" "START REPLICA;" "$STDOUT_PREFIX" # $SERVICIO $ACCION $STDOUT_PREFIX[OPTIONAL]
  done
}


STDOUT_PREFIX=$1

DIR_UTILS=$(dirname "$(realpath "$0")")
DIR_BINS=$DIR_UTILS/bins

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

# Nombre de los servicios 
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Cantidad de maestros
MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)


iniciar_replica
exit 0


