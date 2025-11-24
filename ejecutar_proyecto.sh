#!/bin/bash
# ejecutar_proyecto.sh


######################################################################################################################
############################################### Funciones de utilidades ##############################################
######################################################################################################################

# _verificar_carpetas_necesarias(){
#   # Se verifica que existan las carpetas necesarias del proyecto
#   # Algunas veces el .gitkeep puede no cargarse al repositorio
#   local LISTA=("data/mysql/scripts/bash/master/"
#                "data/mysql/scripts/bash/slave/"
#                "data/mysql/scripts/js/slave/" )

#   echo "INFO ::: Verificando que existan todas las carpetas necesarias ..." && sleep 0.3

#   for RUTA in ${LISTA[@]}; do
#     local RUTA_MKDIR="${DIR_PROYECTO}/${RUTA}"
#     echo "  Verificando: ${RUTA_MKDIR}"
#     mkdir -p "${RUTA_MKDIR}"
#     if [[ $? -eq 0 ]]; then
#       echo "  [OK]"
#     else
#       echo "  [FAIL]"
#     fi
#   done

#   echo "INFO ::: Proceso finalizado!"
# }

iniciar_paso_cero(){
  # Verifica que los contendores existan y lanza mensajes de inicio.
  # ARG $TIPO_REP ["MAESTRO-ESCLAVO", "MAESTRO-MAESTRO", "CIRCULAR", "EN GRUPO"]

  # Se verifica que este construido los servicios
  if [[ $(grep '^BUILD=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    echo "ERROR ::: Debe construir previamente los servicios. Haga ./ejecutar_proyecto.sh -B"
    exit 1
  fi

  echo "[Iniciando proyecto en modo REPLICACIÓN $1]"
  sleep 2
}

crear_tablas_y_insertar_datos(){
  # Las tablas y las inserciones se hacen después para evitar problemas con los esclavos.
  # Las replicas deben contener los mismos datos que el master antes de hacer uso de "START REPLICA;"

  # ARGs $NUM_PASO $MASTER $STDOUT_PREFIX
  NUM_PASO=$1
  MASTER=$2
  STDOUT_PREFIX=$3

  if [[ -z $MASTER ]]; then
    MASTER="$SERVICES_NAME_MASTER"1
  fi

  if [[ -z $STDOUT_PREFIX ]]; then
    STDOUT_PREFIX="  =>"
  fi

  echo "($NUM_PASO) Creando Tablas..."
  NUM_PASO=$(($NUM_PASO+1))

  # Se verifica que anteriormente no se haya creado las tablas
  if [[ $(grep '^DB_CREATE_TABLES=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    if [[ $(grep '^TYPE_SYNC=' $FILE_CONF | cut -d'=' -f2) == "sync" ]]; then
      echo "[DADO QUE EL NIVEL DE SYNC ES 'SYNC' PUEDE TARDAR UNO O DOS MINUTOS EN COMPLETARSE EL PROCESO. ESTO OCURRE LA PRIMERA VEZ]"
    fi

    $DIR_BINS/realizar_query_contenedor.sh "$MASTER" "SOURCE /scripts/sql/crear_tablas.sql" "$STDOUT_PREFIX" # $SERVICIO $ACCION $STDOUT_PREFIX[OPTIONAL]
  
    # Se deja constancia de la configuración
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "DB_CREATE_TABLES" "1" "$FILE_CONF" "No se pudo modificar la propiedad" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]

    else
      echo "$STDOUT_PREFIX Las tablas ya existen!"  
  fi

  echo "($NUM_PASO) Insertando datos en las tablas creadas..."
  if [[ $(grep '^DB_LOAD_DATA=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    $DIR_BINS/realizar_query_contenedor.sh "$MASTER" "SOURCE /scripts/sql/insertar_datos.sql" "$STDOUT_PREFIX"

    # Se deja constancia de la configuración (si fue exitoso)
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "DB_LOAD_DATA" "1" "$FILE_CONF" "No se pudo modificar la propiedad" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]
  else
    echo "$STDOUT_PREFIX Las inserciones iniciales ya fueron realizadas!"
  fi
}

configurar_nivel_de_replicacion(){
 #ARG $TYPE['sync', 'semi-sync', 'async']
  TYPE=$1

  if [[ $TYPE == "semi-sync" ]]; then
      printf "[CONFIGURANDO NIVEL DE SINCRONIZACIÓN: SEMI-SYNC]\n"
      SET_TIMEOUT=$(grep '^SET_TIMEOUT=' "$FILE_CONF" | cut -d'=' -f2)
      SET_REPLICA_COUNT=$(grep '^SET_REPLICA_COUNT=' "$FILE_CONF" | cut -d'=' -f2)

      $DIR_UTILS/conf_nivel_semi_sync.sh "$SET_TIMEOUT" "$SET_REPLICA_COUNT" # $SET_TIMEOUT[OPTIONAL] SET_REPLICA_COUNT[OPTIONAL]
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "CONF_SYNC" "1" "$FILE_CONF"

  elif [[ $TYPE == "sync" ]]; then
      printf "[CONFIGURANDO NIVEL DE SINCRONIZACIÓN: SYNC]\n"
      SET_TIMEOUT=100000

      if [[ $(grep '^REP_M_M=' "$FILE_CONF" | cut -d'=' -f2) -eq 1 ]] || [[ $(grep '^REP_C=' "$FILE_CONF" | cut -d'=' -f2) -eq 1 ]]; then
        SET_REPLICA_COUNT=$MAX_MASTER
      else
        SET_REPLICA_COUNT=$MAX_SLAVE
      fi      

      $DIR_UTILS/conf_nivel_semi_sync.sh "$SET_TIMEOUT" "$SET_REPLICA_COUNT" # $SET_TIMEOUT[OPTIONAL] SET_REPLICA_COUNT[OPTIONAL]
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "CONF_SYNC" "1" "$FILE_CONF"
  fi 

  echo ""
}


iniciar_test(){
  # Para lanzar el test DEBE HABER CREADO, INSTALADO LOS REQUERIMIENTOS E INICIADO EL ENTORNO VIRTUAL!)
  # La versión de python debe ser 3.8;3.12
  if [[ $TEST_SERVICES -eq 1 ]]; then
    sleep 1 && printf "Iniciando TEST...\n" && sleep 3

    $DIR_TESTS/verificar_replicacion_exitosa.sh 
    sleep 1
  fi	
}


iniciar_capa_de_monitoreo(){
  # ARG $FORCE[0|1]
  # Inicia los servicios de prometheus+grafana+cadvisor
  # $FORCE indica que no debe evaluarse la propiedad AUTOMATICALLY_START_MONITORING_LAYER=1

  FORCE=$1

  AUTOMATICALLY_START_MONITORING_LAYER=$(grep '^AUTOMATICALLY_START_MONITORING_LAYER=' $FILE_CONF | cut -d'=' -f2)

  if [[ -z $FORCE ]]; then
    FORCE=0
  fi

  if [[ $FORCE -eq 1 ]] || [[ $AUTOMATICALLY_START_MONITORING_LAYER -eq 1 ]]; then
    echo "INFO ::: Iniciando capa de monitoreo [PROMETHEUS+GRAFANA+CADVISOR]"
    docker compose start mysql_proyecto_replicate_prometheus &
    docker compose start mysql_proyecto_replicate_grafana &
    docker compose start mysql_proyecto_replicate_cadvisor 

    IP=$(hostname -I | awk '{print $1}')
    printf "INFO ::: Se inicio correctamente la capa de monitoreo!
    Ingrese:
 	$IP:8080 [cAdvisor] 
	$IP:9090 [Prometheus]
	$IP:3000 [Grafana] usuario:admin | password:matias_alvarez_data_engineer\n"
  fi
}

detener_capa_de_monitoreo(){
  docker compose stop mysql_proyecto_replicate_prometheus &
  docker compose stop mysql_proyecto_replicate_grafana &
  docker compose stop mysql_proyecto_replicate_cadvisor 

  echo "INFO ::: Se detuvo correctamente la capa de monitoreo!"
}
######################################################################################################################
########################################## Funciones de inicio de topologías #########################################
######################################################################################################################

iniciar_rep_maestro_esclavo(){
  # Se verifica que este construido los servicios
  iniciar_paso_cero "MAESTRO-ESCLAVO"

  master="$SERVICES_NAME_MASTER"1

  echo "(1) [INICIANDO NODOS]"
  echo " => Iniciando NODO [MAESTRO] (1)"

  # Se inicia el nodo maestro
  $DIR_BINS/iniciar_servicios.sh "1" "$SERVICES_NAME_MASTER" "15" # $MAX_SERVICE $NAME_SERV $INT_SLEEP

  # Se inicia los nodos esclavos
  echo " => Iniciando NODO [ESCLAVO] ($MAX_SLAVE)"
  $DIR_BINS/iniciar_servicios.sh "$MAX_SLAVE" "$SERVICES_NAME_SLAVE" "15" # $MAX_SERVICE $NAME_SERV $INT_SLEEP

  echo " => Verificando configuración del modo maestro-esclavo.."
  sleep 1

  # Se configura el modo maestro-esclavo (si no fue realizado anteriormente)
  if [[ $(grep '^REP_M_E=' "$FILE_CONF" | cut -d'=' -f2) -eq 0 ]]; then
    MSG_ERROR="Falló la configuración de la replicación maestro-esclavo. Formatee los servicios con ./ejecutar_proyecto.sh -D. Abortando..."

    $DIR_UTILS/conf_repl_master_slave.sh # $FILE_SCRIPT[OPTIONAL->para Script obtener_datos_binlog.sh]

    # Se deja constancia de la configuración
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "REP_M_E" "1" "$FILE_CONF" "$MSG_ERROR" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]    
  fi
  echo "  [OK]"


  echo "(2) Iniciando MODO ESCLAVO"
  # Se inicia el modo replica en cada nodo esclavo
  $DIR_UTILS/bootstrapping_replicacion_maestro_esclavo.sh 

  # Se configura el nivel de sincronización (si no fue realizado anteriormente)
  if [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) != "async" ]] && [[ $(grep '^CONF_SYNC=' "$FILE_CONF" | cut -d'=' -f2) -eq 0 ]]; then

    # semi-sync
    if [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) == "semi-sync" ]]; then
      configurar_nivel_de_replicacion "semi-sync"

    # sync [RECORDAR: QUE MYSQL REALMENTE NO PERMITE EL MODO SYNC, solo se puede 'simular']
    elif [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) == "sync" ]]; then
      configurar_nivel_de_replicacion "sync"

    fi
    echo "  => Se vuelve a iniciar la replicación..."
    $DIR_UTILS/bootstrapping_replicacion_maestro_esclavo.sh "   =>"
  fi


  if [[ $(grep '^DB_LOAD_DATA=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    crear_tablas_y_insertar_datos "3" "$master" "  =>"  # $NUM_PASO $MASTER $STDOUT_PREFIX 
  fi

  # Se configura la escritura en caracteres del tipo de topología, necesaria para el test en python
  if [[ $(grep '^TOP_TYPE=' $FILE_CONF | cut -d'=' -f2) != "ME" ]]; then
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "TOP_TYPE" "ME" "$FILE_CONF"
  fi

  iniciar_capa_de_monitoreo "0" # $FORCE[0|1]
  iniciar_test
  
  echo "INFO ::: El modo maestro - esclavo se encuentra iniciado!"
}


iniciar_rep_maestro_maestro(){
  # ARGs $TYPE["CIRCULAR", "MAESTRO-MAESTRO"]
  # Dado que los dos modos utilizan la misma configuración pero distinta cantidad de nodos se abstrae en una sola función.

  if [[ $MAX_MASTER -le 1 ]]; then
    echo "ERROR ::: No puede iniciar la replicación maestro-maestro ó anillo con un solo nodo. Configure MAX_MASTER en un valor mayor a uno (y asegurese de que existe la igual o mayor cantidad de servicios master en docker-comopse.yml)"
    exit 1
  fi
  
  TYPE=$1
  if [[ $TYPE == "CIRCULAR" ]]; then
    TOPOLOGIA="CIRCULAR"
    PROPIEDAD_CONF=REP_C
    VALOR_TOP_TYPE="C"
  else
    TOPOLOGIA="MAESTRO-MAESTRO"
    PROPIEDAD_CONF=REP_M_M
    MAX_MASTER=2
    VALOR_TOP_TYPE="MM"
  fi

  # Se verifica que este construido los servicios
  iniciar_paso_cero "$TOPOLOGIA"

  NUM_PASO=1
  printf "($NUM_PASO) [INICIANDO NODOS MAESTROS]\n"
  NUM_PASO=$(($NUM_PASO+1))

  # Se inicia los nodos maestros
  $DIR_BINS/iniciar_servicios.sh "$MAX_MASTER" "$SERVICES_NAME_MASTER" "15" # $MAX_SERVICE $NAME_SERV $INT_SLEEP

  printf  "[Esperando que inicien completamente los servicios]\n"
  
  # Se configura (si no fue realizado anteriormente)
  if [[ $(grep "^$PROPIEDAD_CONF=" "$FILE_CONF" | cut -d'=' -f2) -eq 0 ]]; then
    echo "[INICIANDO CONFIGURACIÓN DE NODOS MAESTROS]" && sleep 180
    MSG_ERROR="Falló la configuración de la replicación $TOPOLOGIA. Formatee los servicios con ./ejecutar_proyecto.sh -D. Abortando..."

    
    $DIR_UTILS/conf_repl_master_master.sh "$TOPOLOGIA"

    # Se deja constancia de la configuración
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "$PROPIEDAD_CONF" "1" "$FILE_CONF" "$MSG_ERROR" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]
    echo ""
  fi

  echo "($NUM_PASO)  Iniciando MODO ESCLAVO en cada nodo maestro"
  NUM_PASO=$(($NUM_PASO+1))

  # Se inicia el modo replica en cada nodo esclavo
  $DIR_UTILS/bootstrapping_replicacion_maestro_maestro.sh "  =>"
  echo ""

  # Se configura el nivel de sincronización (si no fue realizado anteriormente)
  if [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) != "async" ]] && [[ $(grep '^CONF_SYNC=' "$FILE_CONF" | cut -d'=' -f2) -eq 0 ]]; then

    # semi-sync
    if [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) == "semi-sync" ]]; then
      configurar_nivel_de_replicacion "semi-sync"

    # sync [RECORDAR: QUE MYSQL REALMENTE NO PERMITE EL MODO SYNC, solo se puede 'simular']
    elif [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) == "sync" ]]; then
      configurar_nivel_de_replicacion "sync"

    fi
    echo "  => Se vuelve a iniciar la replicación..."
    $DIR_UTILS/bootstrapping_replicacion_maestro_maestro.sh "   =>"
  fi


  if [[ $(grep '^DB_LOAD_DATA=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    master="$SERVICES_NAME_MASTER"1
    crear_tablas_y_insertar_datos "$NUM_PASO" "$master" "  =>"  # $NUM_PASO $MASTER $STDOUT_PREFIX 
    echo ""
  fi

  # Se configura la escritura en caracteres del tipo de topología, necesaria para el test en python
  if [[ $(grep '^TOP_TYPE=' $FILE_CONF | cut -d'=' -f2) != "$VALOR_TOP_TYPE" ]]; then
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "TOP_TYPE" "$VALOR_TOP_TYPE" "$FILE_CONF"
  fi

  iniciar_capa_de_monitoreo "0" # $FORCE[0|1]
  iniciar_test

  echo "INFO ::: El modo $TOPOLOGIA se encuentra iniciado!"
}


iniciar_rep_grupo(){
  # IMPORTANTE: 
  # (1) Para iniciar esta topología se utiliza un nodo maestro y el resto de nodos esclavos. Esto se decide por un tema de diseño y simplicidad, no cambia nada el tipo de nodo a iniciar.
   # Sin importar que el tipo de replicación en grupo sea 'single-primary' ó 'multi-primary'.
   # Es decir si quiere un grupo de 5 nodos debe tener: un nodo maestro y cuatro nodos esclavos definidos en el docker-compose y en el archivo de configuración MAX_SLAVE debe ser 4 y MAX_MASTER debe ser igual o mayor a 1. 
  # (2) Si quiere configurar el tipo de replicación en grupo a utilizar ('single-primary' ó 'multi-primary') configure la propiedad TYPE_REP_GRP en el archivo de configuración. Por defecto es 'single'.

  # Se verifica que este construido los servicios
  iniciar_paso_cero "EN GRUPO"

  if [[ $MAX_MASTER -lt 1 ]] && [[ $MAX_SLAVE -lt 2 ]]; then
    echo "ERROR ::: Se necesitan por lo menos 3 nodos (por diseño MAX_MASTER debe por lo menos ser 1 y MAX_SLAVE debe ser por lo menos 2 y máximo 8)"
  fi

  if [[ $MAX_SLAVE -gt 8 ]]; then
    echo "ERROR ::: Como máximo la replicación en grupo puede contener 9 nodos. Configure MAX_SLAVE en un rango [2;8]. NOTA: El script de iniciación utiliza un nodo maestro para el conteo de nodos."
  fi

  echo "(1) [INICIANDO NODOS NECESARIOS PARA LA REPLICACION EN GRUPO]"
  $DIR_BINS/iniciar_servicios.sh "1" "$SERVICES_NAME_MASTER" "1"
  $DIR_BINS/iniciar_servicios.sh "$MAX_SLAVE" "$SERVICES_NAME_SLAVE" "1"
  
  echo "[Esperando inicio inicial de los servicios]"
  sleep 30

  # Se configura la replicacion por grupo (si no fue realizado anteriormente)
  if [[ $(grep '^REP_GR=' "$FILE_CONF" | cut -d'=' -f2) -eq 0 ]]; then
    echo "[INICIANDO CONFIGURACIÓN DE REPLICACIÓN EN GRUPO]"
    sleep 180
    MSG_ERROR="Falló la configuración de la replicación en grupo. Formate los servicios con ./ejecutar_proyecto.sh -D. Abortando..."

    $DIR_UTILS/conf_repl_group.sh

    # Se deja constancia de la configuración
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "REP_GR" "1" "$FILE_CONF" "$MSG_ERROR" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]
    echo ""
  fi

  echo "(2) [Iniciando Replicación]"
  $DIR_UTILS/bootstrapping_replicacion_por_grupo.sh

  # Se configura el nivel de sincronización (si no fue realizado anteriormente)
  if [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) != "async" ]] && [[ $(grep '^CONF_SYNC=' "$FILE_CONF" | cut -d'=' -f2) -eq 0 ]]; then
    # semi-sync
    if [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) == "semi-sync" ]]; then
      configurar_nivel_de_replicacion "semi-sync"

    # sync [RECORDAR: QUE MYSQL REALMENTE NO PERMITE EL MODO SYNC, solo se puede 'simular']
    elif [[ $(grep '^TYPE_SYNC=' "$FILE_CONF" | cut -d'=' -f2) == "sync" ]]; then
      configurar_nivel_de_replicacion "sync"
    fi

    # Se vuelve a iniciar
    echo "[Volviendo a iniciar la replicación]"
    $DIR_UTILS/bootstrapping_replicacion_por_grupo.sh && sleep 2

  fi

  # Se crean las tablas
  if [[ $(grep '^DB_LOAD_DATA=' $FILE_CONF | cut -d'=' -f2) -eq 0 ]]; then
    master="$SERVICES_NAME_MASTER"1
    crear_tablas_y_insertar_datos "3" "$master" "   =>"  # $NUM_PASO $MASTER $STDOUT_PREFIX 
    echo ""
  fi

  # Se configura la escritura en caracteres del tipo de topología, necesaria para el test en Python
  if [[ $TOP_TYPE != 'GRS' ]] || [[ $TOP_TYPE != 'GRM' ]]; then
    if [[ $(grep '^TYPE_REP_GRP=' $FILE_CONF | cut -d'=' -f2) == "multi" ]]; then
      valor=GRM
    else
      valor=GRS
    fi
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "TOP_TYPE" "$valor" "$FILE_CONF"
  fi

  if [[ $(grep '^USE_MYSQL_ROUTER=' "$FILE_CONF" | cut -d'=' -f2) -eq 1 ]]; then
    echo "INFO ::: Habilitando InnoDB Cluster para el uso de MySQL Router..."
    master="$SERVICES_NAME_MASTER"1
    docker exec -ti  -ti mysql_proyecto_replicate_master_1 bash -c "mysqlsh -u root -p'Mysql_p4ssw0rd2025' --file=/scripts/js/crear_cluster.js" 
  fi

  iniciar_capa_de_monitoreo "0" # $FORCE[0|1]
  iniciar_test 

  echo "INFO ::: El modo Replicación por grupo se encuentra iniciado!"
}


########################################################################################################################
##################################################### Scope GLOBAL ####################################################
########################################################################################################################

## Variables Globales
# Directorio del Proyecto
DIR_PROYECTO=$(dirname "$(realpath "$0")")

DIR_UTILS=$DIR_PROYECTO/utils
DIR_TESTS=$DIR_UTILS/tests
DIR_BINS=$DIR_UTILS/bins

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

# Directorio Script (no precede $DIR_PROYECTO)
DIR_SCRIPT=$(grep '^DIR_SCRIPT=' $FILE_CONF | cut -d'=' -f2)
DIR_SCRIPT_SQL=$(grep '^DIR_SCRIPT_SQL=' $FILE_CONF | cut -d'=' -f2)
DIR_SCRIPT_BASH=$(grep '^DIR_SCRIPT_BASH=' $FILE_CONF | cut -d'=' -f2)

# Nombre de los servicios en docker
SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)

# Cantidad de esclavos y maestros
MAX_MASTER=$(grep '^MAX_MASTER=' $FILE_CONF | cut -d'=' -f2)
MAX_SLAVE=$(grep '^MAX_SLAVE=' $FILE_CONF | cut -d'=' -f2)

# Topología configurada
TOP_TYPE=$(grep '^TOP_TYPE=' $FILE_CONF | cut -d'=' -f2)

# Servicios obligatorios a resetear en caso de destrucción
RESET_SERVICES=("BUILD" "REP_M_E" "REP_M_M" "REP_C" "REP_GR" "TYPE_REP_GRP" "CONF_REP" "CONF_REP_USER" "CONF_MY_DB" "DB_CREATE_TABLES" "DB_LOAD_DATA")

# Testea el correcto funcionamiento del nodo maestro y replica luego de iniciarse el servicio (si su valor es 1).
TEST_SERVICES=$(grep '^TEST_SERVICES=' $FILE_CONF | cut -d'=' -f2)

if [[ $# -eq 0 ]]; then
  $DIR_BINS/usage.sh
else
  while getopts ":BdDSAmMcglLh" opt; do
    case $opt in
          B) $DIR_BINS/construir_servicios.sh ;;
          d) $DIR_BINS/destruir_servicios.sh "" ;;  # $FLAG[-v|--volume|""]
          D) $DIR_BINS/destruir_servicios.sh "-v" ;; 
          S) 
            $DIR_BINS/finalizar_servicios.sh  #  $SERVICES_NAME_MASTER[OPTIONAL] $SERVICES_NAME_SLAVE[OPTIONAL] $MAX_MASTER[OPTIONAL] $MAX_SLAVE[OPTIONAL] 
            detener_capa_de_monitoreo ;;
          A) $DIR_BINS/iniciar_todos_los_servicios.sh ;; # $SERVICES_NAME_MASTER[OPTIONAL] $SERVICES_NAME_SLAVE[OPTIONAL] $MAX_MASTER[OPTIONAL] $MAX_SLAVE[OPTIONAL] $SLEEP[OPTIONAL]
          m) iniciar_rep_maestro_esclavo ;; 
          M) iniciar_rep_maestro_maestro "MAESTRO-MAESTRO" ;; # $TYPE["CIRCULAR", "MAESTRO-MAESTRO"]
          c) iniciar_rep_maestro_maestro "CIRCULAR" ;;  
          g) iniciar_rep_grupo ;; 
          l) iniciar_capa_de_monitoreo "1" ;; # $FORCE[0|1] 
          L) detener_capa_de_monitoreo ;;
	  *) $DIR_BINS/usage.sh ;; 
    esac
  done
fi

exit 0