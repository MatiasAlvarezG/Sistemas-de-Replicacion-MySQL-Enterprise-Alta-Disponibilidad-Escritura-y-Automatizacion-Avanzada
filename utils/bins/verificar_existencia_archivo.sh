#!/bin/bash
# verificar_existencia_archivo.sh
# ARG $FILE $STDOUT_PREFIX

verificar_existencia(){
  if [[ -z $FILE ]]; then
    echo "ERROR ::: Debe pasar una ruta para verificar la existencia de un archivo"
    exit 1
  fi 

  if [[ ! -f $FILE ]]; then
    echo "ERROR ::: No existe $FILE"
    exit 1
  fi 

  echo "$STDOUT_PREFIX [OK]"
}

FILE=$1
STDOUT_PREFIX=$2

if [[ -z $STDOUT_PREFIX ]]; then
  STDOUT_PREFIX="  =>"
fi

verificar_existencia 
exit 0