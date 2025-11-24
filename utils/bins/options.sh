#!/bin/bash

# options.sh
# Mensaje de opciones interactiva para el script: configurar_proyecto.sh

options(){
  printf "Seleccione una opción:
        1) Agregar nodo maestro.
        2) Agregar nodo esclavo.
        3) Eliminar nodo maestro.
        4) Eliminar nodo esclavo.
        5) Restaurar docker-compose.yml.
        6) Configurar conf.dat según necesidades.
        0) Salir.
"
}

options
