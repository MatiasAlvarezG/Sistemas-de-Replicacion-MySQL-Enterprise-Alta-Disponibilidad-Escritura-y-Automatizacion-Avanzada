#!/bin/bash

# bootstrapping_replicacion_maestro_maestro.sh
# ARG $STDOUT_PREFIX

iniciar_replica(){
  # Iniciando replica
  for ((i=1;i<=$MAX_MASTER;i++)); 
  do
    servicio="${SERVICES_NAME_MASTER}${i}"
    channel=master_"$i"
    $DIR_BINS/realizar_query_contenedor.sh "$servicio" "START REPLICA FOR CHANNEL \"$channel\"" "$STDOUT_PREFIX" # $SERVICIO $ACCION $STDOUT_PREFIX[OPTIONAL]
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
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)

# Cantidad de maestros
REP_M_M=$(grep '^REP_M_M=' $FILE_CONF | cut -d'=' -f2)
REP_C=$(grep '^REP_C=' $FILE_CONF | cut -d'=' -f2)

if [[ $REP_M_M -eq 1 ]] && [[ $REP_C -eq 0 ]]; then
  MAX_MASTER=2
else
  MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
fi

iniciar_replica
exit 0


