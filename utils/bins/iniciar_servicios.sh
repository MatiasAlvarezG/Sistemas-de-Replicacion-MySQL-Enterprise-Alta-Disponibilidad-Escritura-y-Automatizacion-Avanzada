#!/bin/bash

# iniciar_servicios.sh

# ARGS: $MAX_SERVICE $NAME_SERV $INT_SLEEP
# EJ:   "$MAX_MASTER" "$SERVICES_NAME_MASTER" "5" 

iniciar_servicio() {

  for (( i=1; i<=$MAX_SERVICE; i++ ));
  do    
    servicio="${NAME_SERV}${i}"
    echo "  => Iniciando el servicio $servicio.."
    docker compose start "$servicio" &&
    sleep $SLEEP
  done
}

if [[ $# -ne 3 ]]; then
  echo "ERROR ::: Debe pasarse 3 argumentos: \$MAX_SERVICE \$NAME_SERV \$INT_SLEEP. Por ejemplo ./iniciar_servicios.sh '3' 'mysql_proyecto_replicate_slave_' '5'"
  exit 1
fi

MAX_SERVICE=$1
NAME_SERV=$2
SLEEP=$3

if [[ -z $MAX_SERVICE ]]; then
  echo "ERROR ::: No pasó la cantidad de nodos a procesar!"
  exit 1
fi

if [[ -z $NAME_SERV ]]; then
  echo "ERROR ::: No pasó el nombre del servicio a iniciar!"
  exit 1
fi

if [[ -z $SLEEP ]]; then
  SLEEP=5
fi

iniciar_servicio "$MAX_SERVICE" "$NAME_SERV" "$SLEEP"
exit 0
