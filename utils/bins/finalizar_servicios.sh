#!/bin/bash
# finalizar_servicios.sh
# ARGs $SERVICES_NAME_MASTER $SERVICES_NAME_SLAVE $MAX_MASTER $MAX_SLAVE
# En caso de no pasar ningún valor se tomarán de conf.dat
# Siempre se finaliza primero los nodos esclavos y por último el nodo maestro.

finalizar_servicios(){
  # Se finaliza los nodos esclavos
  for (( i=1; i<="$MAX_SLAVE"; i++ ));
    do
      servicio="$SERVICES_NAME_SLAVE"$i
      docker compose stop "$servicio"
  done

  # Se finaliza los nodo maestros
  for (( i=1; i<="$MAX_MASTER"; i++ ));
    do
      servicio="$SERVICES_NAME_MASTER"$i
      docker compose stop "$servicio"
  done
}

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_PROYECTO="$DIR_BINS/../.."

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

SERVICES_NAME_SLAVE=$2
SERVICES_NAME_MASTER=$1
MAX_MASTER=$3
MAX_SLAVE=$4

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

finalizar_servicios
exit 0
