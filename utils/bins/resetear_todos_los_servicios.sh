#!/bin/bash

# resetear_todos_los_servicios.sh
# $NAME_MASTER[OPTIONAL] $MAX_MASTER[OPTIONAL] $NAME_SLAVE[OPTIONAL] $MAX_SLAVE[OPTIONAL] $SHOW_MSG[1|0] $STDOUT_PREFIX[OPTIONAL]
# En caso de no pasarse valores se tomarán los datos de conf.dat

resetear(){
  # Se resetean todos los servicios
  $DIR_BINS/resetear_servicios.sh "$SERVICES_NAME_MASTER" "$MAX_MASTER" "$SHOW_MSG" "Maestros" "STDOUT_PREFIX" # $NAME_SERV $MAX $SHOW_MSG[1|0] $TYPE_SERV[OPTIONAL:'Maestro/s'|'Esclavo/s'] $STDOUT_PREFIX[OPTIONAL] 
  
  $DIR_BINS/resetear_servicios.sh "$SERVICES_NAME_SLAVE" "$MAX_SLAVE" "$SHOW_MSG" "" "STDOUT_PREFIX"
  
}

# Directorio del Proyecto
DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

# Nombre de los servicios 
SERVICES_NAME_MASTER=$1
MAX_MASTER=$2
SERVICES_NAME_SLAVE=$3
MAX_SLAVE=$4
SHOW_MSG=$5
STDOUT_PREFIX=$6
TYPE_SERV=

if [[ -z $SERVICES_NAME_MASTER ]]; then
  SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)
fi

if [[ -z $SERVICES_NAME_SLAVE ]]; then
  SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)
fi

if [[ -z $MAX_MASTER ]]; then
  MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
fi

if [[ -z $MAX_SLAVE ]]; then
  MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)
fi

if [[ $MAX_MASTER -gt 1 ]]; then
  TYPE_SERV=Maestros
else
  TYPE_SERV=Maestro
fi

if [[ $MAX_SLAVE -gt 1 ]]; then
  TYPE_SERV=Esclavos
else
 TYPE_SERV=Esclavo
fi

resetear
