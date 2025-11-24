#!/bin/bash

# resetear_servicio.sh
# ARGs $NAME_SERV $MAX $SHOW_MSG[1|0] $TYPE_SERV[OPTIONAL:'Maestro/s'|'Esclavo/s'] $STDOUT_PREFIX[OPTIONAL] 
# NOTA: $TYPE_SERV y $STDOUT_PREFIX es utilizado si SHOW_MSG es 1. TYPE_SERV puede saber su valor a través de conf.dat pero puede pasarse su valor.

resetear_servicios(){

  if [[ $SHOW_MSG -eq 1 ]]; then
    echo "$STDOUT_PREFIX Reseteando servicio $TYPE_SERV..." 
  fi

  for ((i=1;i<=$MAX;i++));
  do
    servicio="${NAME_SERV}${i}"

    if [[ $SHOW_MSG -eq 1 ]]; then
      echo "$STDOUT_PREFIX  Reseteando "$servicio"..." 
    fi

    docker compose restart $servicio
  done
}

NAME_SERV=$1
MAX=$2
SHOW_MSG=$3
TYPE_SERV=$4
STDOUT_PREFIX=$5

if [[ -z $NAME_SERV ]]; then
  echo "ERROR ::: Debe pasar el nombre del servicio a resetear!"
  exit 1
fi

if [[ -z $MAX ]]; then
  echo "INFO ::: No pasó la cantidad de nodos a resetear, usando valor por defecto (1)!"
  MAX=1
fi

if [[ -z $SHOW_MSG ]] || [[ $SHOW_MSG -ne 1 ]]; then
  SHOW_MSG=0
fi

if [[ -z $TYPE_SERV ]]; then
  if [[ $NAME_SERV =~ master ]]; then
    TYPE_SERV="master encontrado"
  elif [[ $NAME_SERV =~ slave ]]; then
    TYPE_SERV="slave encontrado"
  else
    TYPE_SERV="[SIN NOMBRE]" 
  fi
fi

resetear_servicios
exit 0

