#!/bin/bash
# subir_archivo.sh

subir_archivo(){
  # ARGs $SERVICE $PATH_HOST $PATH_CONTAINER $STDOUT_PREFIX

  SERVICE=$1
  PATH_HOST=$2
  PATH_CONTAINER=$3
  STDOUT_PREFIX=$4
  
  if [[ -z $SERVICE ]]; then
    echo "ERROR ::: No paso el valor de un contenedor de MySQL!"
    exit 1
  fi

  if [[ -z $PATH_HOST ]]; then
    echo "ERROR ::: Debe proveer la ruta del archivo a subir!"
    exit 1
  fi

  if [[ -z $PATH_CONTAINER ]]; then
    echo "ERROR ::: No puede subir un archivo al contenedor $1 si no provee una ruta!"
    exit 1
  fi

  docker cp $PATH_HOST $SERVICE:$PATH_CONTAINER 
  $DIR_BINS/verificar_salida.sh "$?" "1" "$STDOUT_PREFIX" # $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX[OPTIONAL]
}

DIR_BINS=$(dirname "$(realpath "$0")")
subir_archivo "$1" "$2" "$3" "$4"
exit 0
