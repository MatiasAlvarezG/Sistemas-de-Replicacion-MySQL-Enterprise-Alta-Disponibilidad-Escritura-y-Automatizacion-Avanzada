#!/bin/bash
# verificar_salida.sh

verificar_salida(){
  # ARG $STDOUT $THROW_EXIT_ON_FAILURE $STDOUT_PREFIX
  # $THROW_EXIT_ON_FAILURE Debe ser [0;1] y especifica si debe lanzar exit 1
  # $STDOUT_PREFIX caracteres que precede a la salida de 'OK' ó 'FAIL'
   
  # STDOUT=$1
  # THROW_EXIT_ON_FAILURE=$2
  # STDOUT_PREFIX=$3

  if [[ -z $THROW_EXIT_ON_FAILURE ]]; then
  THROW_EXIT_ON_FAILURE=0
  fi

  if [[ -z $STDOUT_PREFIX ]]; then
    STDOUT_PREFIX="  =>"
  fi

  if [[ $STDOUT -eq 0 ]]; then
    echo "$STDOUT_PREFIX [OK]"
  else
    echo "$STDOUT_PREFIX [FAIL]"
    if [[ $THROW_EXIT_ON_FAILURE -eq 1 ]]; then
      echo "ERROR ::: No se puede seguir con la ejecución... abortando..."
      exit 1
    fi
  fi
}

STDOUT=$1
THROW_EXIT_ON_FAILURE=$2
STDOUT_PREFIX=$3

verificar_salida # "$STDOUT" "$THROW_EXIT_ON_FAILURE" "$STDOUT_PREFIX"
exit 0
