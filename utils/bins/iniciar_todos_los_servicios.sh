#!/bin/bash
# iniciar_todos_los_servicios.sh
# ARGs $SERVICES_NAME_MASTER[OPTIONAL] $SERVICES_NAME_SLAVE[OPTIONAL] $MAX_MASTER[OPTIONAL] $MAX_SLAVE[OPTIONAL] $SLEEP[OPTIONAL]
# En caso de no pasarse argumentos se tomarán los valores de conf.dat y en el caso de $SLEEP tomará el valor 3.

iniciar_todos_los_servicios(){
  # Se inicia los nodos maestros
  echo "Iniciando [MAESTROS]"
  $DIR_BINS/iniciar_servicios.sh $MAX_MASTER $SERVICES_NAME_MASTER $SLEEP

  # Se inicia los nodos esclavos
  echo "Iniciando [ESCLAVOS]"
  $DIR_BINS/iniciar_servicio.sh "$MAX_SLAVE" "$SERVICES_NAME_SLAVE" "$SLEEP"
}

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_PROYECTO="$DIR_BINS/../.."

if [[ $# -eq 0 ]]; then
  # Directorio y archivo de configuración
  DIR_CONF=$DIR_PROYECTO/data/mysql/conf
  FILE_CONF=$DIR_CONF/conf.dat

  DIR_MY_CONF=$DIR_PROYECTO/data/mysql/conf/cluster
  FILE_MY_CONF=$DIR_MY_CONF/my.cnf

  SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)
  SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)

  MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
  MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)

else 
  SERVICES_NAME_MASTER=$1
  SERVICES_NAME_SLAVE=$2

  MAX_MASTER=$3
  MAX_SLAVE=$4
  
  SLEEP=$5
fi

if [[ -z $SLEEP ]]; then
  SLEEP=3
fi

iniciar_todos_los_servicios

exit 0
