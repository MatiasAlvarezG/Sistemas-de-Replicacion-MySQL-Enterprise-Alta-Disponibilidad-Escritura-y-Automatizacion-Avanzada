#!/bin/bash

# verificar_valor_no_nulo.sh
# ARGs $nombre_var $valor_var

echo "     =>  $1 : $2"
if [[ -z $2 ]]; then
  echo "  => ERROR ::: No se pudo obtener $1"  
  exit 1
fi

exit 0
