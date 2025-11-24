#!/bin/bash

# gestionar_status_replica.sh
# ARG $SERVICIO $ESTADO[OFF|ON] $AGREGADO_NECESARIO[OPTIONAL]  $THROW_EXIT_ON_FAILURE[OPTIONAL] $STDOUT_PREFIX[OPTIONAL]
# Si $ESTADO esta vacío por default se interpreta como OFF (detiene replica)
# Si se necesita dar mas información se debe pasar por el parámetro $AGREGADO_NECESARIO (por ejemplo para realizar un: START REPLICA FOR CHANNEL 'master_1')

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

SERVICIO=$1
ESTADO=$2
AGREGADO_NECESARIO=$3
THROW_EXIT_ON_FAILURE=$4
STDOUT_PREFIX=$5

if [[ $ESTADO == "ON" ]]; then
  ACCION="START REPLICA $AGREGADO_NECESARIO;"
else
  ACCION="STOP REPLICA $AGREGADO_NECESARIO;"

$DIR_BINS/realizar_query_contenedor.sh "$SERVICIO" "$ACCION" "$THROW_EXIT_ON_FAILURE" "$STDOUT_PREFIX" # ARGs $SERVICIO $ACCION $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]
exit 0