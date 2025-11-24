#!/bin/bash

#construir_servicios.sh

construir_servicios(){
  # Se verifica si ya se realizó el proceso anteriormente
  if [[ $(grep '^BUILD=' $FILE_CONF | cut -d'=' -f2) -eq 1 ]]; then
    $DIR_BINS/escribir_comentario.sh "INFO ::: Los servicios ya fueron construidos!"
    $DIR_BINS/usage.sh
    exit 0
  fi

  echo "[Iniciando construcción de los servicios]"
  sleep 1
  cd $DIR_PROYECTO
  docker compose up --build --no-start

  if [[ $? -eq 0 ]]; then
     $DIR_BINS/escribir_comentario.sh "INFO ::: Se creo con éxito todos los servicios!"
    sed -i 's/^BUILD=[^ ]*/BUILD=1/' $FILE_CONF
    $DIR_BINS/usage.sh
    exit 0
  else
     $DIR_BINS/escribir_comentario.sh "ERROR ::: No se pudo crear con éxito los contenedores!"
    exit 1
  fi
}

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

construir_servicios
exit 0