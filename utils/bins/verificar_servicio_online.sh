#!/bin/bash
# verificar_servicio_online.sh
# ARG $SERVICIO

if [[ -z $1 ]]; then
  echo "ERROR ::: Debe pasarse el nombre de un servicio para verificar si esta Online!"
  exit 1
fi

resultado=$(docker ps --filter "name=$1" --format "{{.Names}}")

if [[ -z "$resultado" ]]; then
  echo 0
else
  echo 1
fi

