#!/bin/bash
# usage_modificar_proyecto.sh

# Mensaje de uso para modificar_proyecto.sh

usage() {
  printf "(A) Puede no utilizar flags y elegir su opción al ejecutar el script:
        1) Agregar nodo maestro.
        2) Agregar nodo esclavo.
        3) Eliminar nodo maestro.
        4) Eliminar nodo esclavo.
        5) Restaurar docker-compose.yml.
        6) Configurar conf.dat según necesidades.
        0) Salir.

        (B) Puede utilizar flags:
           Agregar (N) nodo maestro: --add-master [1-9]
           Agregar (N) nodo esclavo: --add-slave [1-9]
           Eliminar (N) nodo maestro: --remove-master [1-9]
           Eliminar (N) nodo esclavo: --remove-slave [1-9]
           Restaurar docker-compose.yml: --restore-docker-compose [\"last\"|\"name\"|\"original\"] -> \"last\" restaura la última versión | \"name\" según el nombre del fichero | \"original\" el docker-compose que viene por defecto.
           Configurar conf.dat según necesidades:
		--conf [opt]
                    opt:
			--set-max-[master|slave] : Establecer cantidad de nodo a utilizar según el tipo.
                        --set-sync[async|semi-sync|sync] : Establece el nivel de sincronización.
                        --set-test[0|1] : Establece si debe realizarse el test cada vez que se inicia alguna topología. 
                        --set-services-name-[master|slave] \"nombre\" : Establecer el nombre de servicio y contenedor (DEBE SER IGUAL PARA TODOS EN docker-compose.yml).
                        --set-host-name-[master|slave] \"host\" : Establecer el nombre de host. (DEBE SER IGUAL PARA TODOS EN docker-compose.yml).
                        --set-timetout [10000-N] : Establecer el tiempo de espera de sincronización de un nodo
                        --set-replica-count [1-N] : Establecer cuantos nodos deben sincronizarse
                        --set-type-rep-group ['single'|'multi'] : Establecer el modo para la replicación en grupo
                        --set-use-mysql-router [0|1] : Establecer el uso de MySQL Router para la replicación en grupo
                        --set-start-monitoring-layer [0|1] : Establecer si debe iniciarse la capa de monitorización cada vez que se inicia una topología.

           NOTA: Debe ignorarse los corchetes.
"
}

usage