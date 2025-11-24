#!/bin/bash

# configurar_proyecto.sh

# Este script configura el proyecto, permitiendo agregar/eliminar nodos maestros y esclavos en docker-compose.yml,
# junto con sus volúmenes asociados. También modifica conf.dat, que almacena información para ./ejecutar_proyecto.sh,
# como la cantidad de servicios a iniciar (MAX_SLAVE & MAX_MASTER), nombres de servicios, hosts, nivel de sincronización,
# y opciones de test. Además, gestiona copias de seguridad, restaurándolas si es necesario (almacenadas en /backups).
# Antes de modificar docker-compose.yml, se genera una copia de seguridad; en caso de falla, se restaura la última
# versión estable. Puede usarse mediante flags o de forma interactiva. Ejecute ./configurar_proyecto.sh --help para
# ver todas las opciones disponibles.
# IMPORTANTE: Toda configuración relacionada al docker-compose.yml debe realizarse previo formateo de los servicios.
#  Ejecute: ./ejecutar_proyecto.sh -D (recomendado ya que elimina los volumenes) ó ./ejecutar_proyecto.sh -d
# y prosiga con los nuevos requerimientos para su docker-compose.yml.
# Tener en cuenta que el flag --conf determina la configuración de conf.dat. 
# Se debe seguír el orden: ./configurar_proyecto [opts_docker_compose_1 ... N] --conf [opt_conf.dat_1 ... M].

calcular_nodos_maximos_a_agregar(){
  # ARGs $NODOS_CREADOS 

  NODOS_CREADOS=$1

  if [[ -z $NODOS_CREADOS ]]; then
    echo "ERROR ::: No se pasó la cantidad de nodos existentes. Revise la propiedad {MASTER|SLAVES}_CREADOS en conf.dat"
    exit 1
  fi

  PUEDE_AGREGAR=$((9-$NODOS_CREADOS))

  if [[ $PUEDE_AGREGAR -le 0 ]]; then
    echo "INFO ::: Ya no puede agregar mas nodos maestros!"
    exit 1
  fi
  
  echo "$PUEDE_AGREGAR"
}


retornar_cantidad_garantizada_a_agregar(){
  # Retorna la cantidad exacta que se puede agregar, en caso de pasar una mayor a la posible se pasa el máximo valor posible
  #ARG $CANT $PUEDE_AGREGAR

  CANT=$1
  PUEDE_AGREGAR=$2

  if [[ $CANT -le 0 ]]; then
    echo "INFO ::: Ingreso cero o un valor negativo. Cerrando..."
    exit 1
  fi

  if [[ $CANT -gt $PUEDE_AGREGAR ]]; then
    echo "INFO ::: Agrego un valor mayor a sus posibilidades. Se cambió su valor al permitido ($PUEDE_AGREGAR)!"
    CANT=$PUEDE_AGREGAR
  fi

  echo "$CANT"
}


calcular_cantidad_de_nodos_a_agregar(){
  # ARGs $NODOS_CREADOS 

  NODOS_CREADOS=$1

  PUEDE_AGREGAR=$(calcular_nodos_maximos_a_agregar "$NODOS_CREADOS")
  read -p "¿Cuantos nodos desea agregar? (MIN: 1 - MAX: $PUEDE_AGREGAR) " CANT

  echo "$(retornar_cantidad_garantizada_a_agregar "$CANT" "$PUEDE_AGREGAR")" # "$CANT" 
}


actualizar_propiedades(){
  # ARG $ES_MAESTRO[0|1] 

  if [[ $ES_MAESTRO -eq 1 ]]; then
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "ULTIMO_PUERTO_MAESTRO" "$ULTIMO_PUERTO_MAESTRO" "$FILE_CONF" "No se pudo modificar ULTIMO_PUERTO_MAESTRO en $FILE_CONF" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::]
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "ULTIMO_SERVER_ID_MAESTRO" "$ULTIMO_SERVER_ID_MAESTRO" "$FILE_CONF" "No se pudo modificar ULTIMO_SERVER_ID_MAESTRO en $FILE_CONF"
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "MASTER_CREADOS" "$MASTER_CREADOS" "$FILE_CONF" "No se pudo modificar MASTER_CREADOS en $FILE_CONF"

    # Se verifica si debe acomodarse la cantidad de nodos utilizar en cada nuevo proceso de inicio de topología
    if [[ $MAX_MASTER -gt $MASTER_CREADOS ]]; then
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "MAX_MASTER" "$MASTER_CREADOS" "$FILE_CONF" "No se pudo modificar MAX_MASTER en $FILE_CONF"
    fi

  else
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "ULTIMO_PUERTO_ESCLAVO" "$ULTIMO_PUERTO_ESCLAVO" "$FILE_CONF" "No se pudo modificar ULTIMO_PUERTO_ESCLAVO en $FILE_CONF"
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "ULTIMO_SERVER_ID_ESCLAVO" "$ULTIMO_SERVER_ID_ESCLAVO" "$FILE_CONF" "No se pudo modificar ULTIMO_SERVER_ID_ESCLAVOO en $FILE_CONF"
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "SLAVES_CREADOS" "$SLAVES_CREADOS" "$FILE_CONF" "No se pudo modificar SLAVES_CREADOS en $FILE_CONF"

    if [[ $MAX_SLAVE -gt $SLAVES_CREADOS ]]; then
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "MAX_SLAVE" "$SLAVES_CREADOS" "$FILE_CONF" "No se pudo modificar MAX_SLAVE en $FILE_CONF"
    fi

  fi
}


agregar_servicio(){
  # $ES_MAESTRO[0|1] $CANT[OPTIONAL]

  ES_MAESTRO=$1
  CANT=$2

  if [[ $ES_MAESTRO -eq 1 ]]; then
    if [[ -z $CANT ]]; then
      CANT=$(calcular_cantidad_de_nodos_a_agregar "$MASTER_CREADOS")
    fi
    TIPO_NODO="MAESTROS"
  else
    if [[ -z $CANT ]]; then
      CANT=$(calcular_cantidad_de_nodos_a_agregar "$SLAVES_CREADOS")
    fi
    TIPO_NODO="ESCLAVOS"
  fi

  echo "INFO ::: Se crea una copia del docker-compose.yml (en caso de falla del proceso se restaura)..."
  $DIR_BINS/gestionar_backup.sh "crear" "$NAME" # $ACCION[crear|restaurar]

  for ((i=0;i<$CANT;i++)); 
  do
    # Se definen los valores para cada propiedad según el tipo de nodo
    if [[ $ES_MAESTRO -eq 1 ]]; then
      VALOR_NODO=$(($MASTER_CREADOS+$i+1))
      ULTIMO_PUERTO_MAESTRO=$((ULTIMO_PUERTO_MAESTRO + 2))
      ULTIMO_SERVER_ID_MAESTRO=$((ULTIMO_SERVER_ID_MAESTRO + 2))
      CARPETA_DF=dockerfiles/master/Dockerfile
      ROOT_HOST="MYSQL_ROOT_HOST: '%'"

      PUERTO="$ULTIMO_PUERTO_MAESTRO"
      VOLUMEN=vol_mysql_master_${VALOR_NODO}
      SERVER_ID=$ULTIMO_SERVER_ID_MAESTRO
      NOMBRE="$SERVICES_NAME_MASTER"$VALOR_NODO
      HOST="$HOST_MASTER"$VALOR_NODO

    else
      VALOR_NODO=$(($SLAVES_CREADOS+$i+1))
      ULTIMO_PUERTO_ESCLAVO=$((ULTIMO_PUERTO_ESCLAVO + 2))
      ULTIMO_SERVER_ID_ESCLAVO=$((ULTIMO_SERVER_ID_ESCLAVO + 2))
      CARPETA_DF=dockerfiles/slave/Dockerfile
      ROOT_HOST="# MYSQL_ROOT_HOST: '%'"

      PUERTO="$ULTIMO_PUERTO_ESCLAVO"
      VOLUMEN=vol_mysql_slave_${VALOR_NODO}
      SERVER_ID=$ULTIMO_SERVER_ID_ESCLAVO
      NOMBRE="$SERVICES_NAME_SLAVE"$VALOR_NODO
      HOST="$HOST_SLAVE"$VALOR_NODO

    fi

    # IMPORTANTE: Si en algún momento decide agregar más configuraciones en "command" mantenga el arreglo en una sola línea.
    # Tenga en cuenta que ademas debería agregar el nuevo command en el docker-compose de los servicios ya creados previamente.
    # (a menos que la configuración no afecte a los servicios creados ó a la replicación en curso).
    TEMPLATE="
  $NOMBRE:
    build:
      context: .
      dockerfile: $CARPETA_DF
    container_name: $NOMBRE
    hostname: $HOST
    environment:
      $ROOT_HOST
      <<: *mysql-default-environment
    volumes:
      - $VOLUMEN:/var/lib/mysql
    ports:
      - \"$PUERTO:3306\"
    networks:
      - net_min_proyecto_replicate_db
    command: [ \"mysqld\", \"--server-id=$SERVER_ID\" ]

#### [INSERTAR NUEVOS $TIPO_NODO DESDE AQUI] ####
"
      # Se agrega el servicio al docker-compose.yml
      sed -i "/#### \[INSERTAR NUEVOS $TIPO_NODO DESDE AQUI\] ####/ {
          r /dev/stdin
          d
      }" docker-compose.yml <<< "$TEMPLATE"

    if [[ $? -ne 0 ]]; then
      echo "ERROR :: No se pudo agregar la definición del nuevo servicio ($NOMBRE)!"
      restaurar_docker_compose "last" # $CASO[OPTIONAL|last|name|original] $NAME[OPTIONAL->$CASO=name]
      exit 1
    fi

      # Se actualiza el volumen
      sed -i "/^volumes:/a \ \ \ \ $VOLUMEN:" docker-compose.yml

    if [[ $? -ne 0 ]]; then
      echo "ERROR :: No se pudo actualizar el volumen"
      restaurar_docker_compose "last"
      exit 1
    fi

    done

    # Se actualiza el archivo de configuración
    if [[ $ES_MAESTRO -eq 1 ]]; then
      MASTER_CREADOS=$(($MASTER_CREADOS+$CANT))
    else
      SLAVES_CREADOS=$(($SLAVES_CREADOS+$CANT))
    fi

    actualizar_propiedades "$ES_MAESTRO" # $ES_MAESTRO[0|1]

    echo "INFO ::: La solicitud fue procesada con éxito."
    exit 0
}


eliminar_nodo(){
  #ARG $ES_MAESTRO $CANT

  ES_MAESTRO=$1
  CANT=$2

  if [[ $ES_MAESTRO -eq 1 ]]; then
    MAX=$MASTER_CREADOS
    TIPO_NODO="MAESTROS"
  else
    MAX=$SLAVES_CREADOS
    TIPO_NODO="ESCLAVOS"
  fi

  if [[ -z $CANT ]]; then
    read -p "¿Cuantos nodos desea eliminar? (MIN: 1 - MAX: $MAX) " CANT
  fi

  if [[ $CANT -le 0 ]]; then
    echo "INFO ::: Ingreso cero o un valor negativo. Cerrando..."
    exit 1
  elif [[ $CANT -gt $MAX ]]; then
    echo "INFO ::: Agrego una cantidad superior a la existente, se asume que desea eliminar todos los nodos."
    CANT=$MAX
  fi

  echo "INFO ::: Se crea una copia del docker-compose.yml (en caso de falla del proceso se restaura)..."
  $DIR_BINS/gestionar_backup.sh "crear" "$NAME" # $ACCION[crear|restaurar]

  for ((i=0;i<$CANT;i++)); 
  do
    if [[ $ES_MAESTRO -eq 1 ]]; then
      VALOR_NODO=$(($MASTER_CREADOS-$i))
      ULTIMO_PUERTO_MAESTRO=$((ULTIMO_PUERTO_MAESTRO - 2))
      ULTIMO_SERVER_ID_MAESTRO=$((ULTIMO_SERVER_ID_MAESTRO - 2))
      VOLUMEN=vol_mysql_master_${VALOR_NODO}
      SERVER_ID=$ULTIMO_SERVER_ID_MAESTRO
      NOMBRE="$SERVICES_NAME_MASTER"$VALOR_NODO
      HOST="$HOST_MASTER"$VALOR_NODO

    else
      VALOR_NODO=$(($SLAVES_CREADOS-$i))
      ULTIMO_PUERTO_ESCLAVO=$((ULTIMO_PUERTO_ESCLAVO - 2))
      ULTIMO_SERVER_ID_ESCLAVO=$((ULTIMO_SERVER_ID_ESCLAVO - 2))
      PUERTO="$ULTIMO_PUERTO_ESCLAVO"
      VOLUMEN=vol_mysql_slave_${VALOR_NODO}
      SERVER_ID=$ULTIMO_SERVER_ID_ESCLAVO
      NOMBRE="$SERVICES_NAME_SLAVE"$VALOR_NODO
      HOST="$HOST_SLAVE"$VALOR_NODO

    fi

    # Se elimina el servicio del docker-compose.yml
    sed -i "/$NOMBRE/,/command:/d" docker-compose.yml
    if [[ $? -ne 0 ]]; then
      echo "ERROR :: No se pudo eliminar la definición del servicio ($NOMBRE)!"
      restaurar_docker_compose "last" # $CASO[OPTIONAL|last|name|original] $NAME[OPTIONAL->$CASO=name]
      exit 1
    fi

    # Se elimina el volumen 
    sed -i "/$VOLUMEN:/d" docker-compose.yml

    if [[ $? -ne 0 ]]; then
      echo "ERROR :: No se pudo eliminar el volumen ($VOLUMEN)!"
      restaurar_docker_compose "last"
      exit 1
    fi
  done

    # Se actualiza el archivo de configuración
    if [[ $ES_MAESTRO -eq 1 ]]; then
      MASTER_CREADOS=$(($MASTER_CREADOS-$CANT))
    else
      SLAVES_CREADOS=$(($SLAVES_CREADOS-$CANT))
    fi

    actualizar_propiedades "$ES_MAESTRO" # $ES_MAESTRO[0|1]

    echo "INFO ::: La solicitud fue procesada con éxito."
    exit 0
}


restaurar_docker_compose(){
  # ARGs $CASO[OPTIONAL|last|name|original] $NAME[OPTIONAL->$CASO=name]
  # Si no se pasa $CASO entonces se le pregunta al usuario

  CASO=$1
  NAME=$2
  
  if [[ -z $CASO ]]; then
    read -p "¿Qué caso desea abordar? [\"last\", \"name\", \"original\"]?" CASO
  fi

  if [[ $CASO == "last" ]]; then
    NAME=$(grep ^BK_NAME_DOCKER_COMPOSE_LAST= $FILE_CONF | cut -d'=' -f2)

    if [[ -z $NAME ]]; then
      NAME=$(grep ^BK_NAME_DOCKER_COMPOSE_ORIGINAL= $FILE_CONF | cut -d'=' -f2)
    fi

  elif [[ $CASO == "name" ]]; then

    if [[ -z $NAME ]]; then
      read -p "¿Cúal es el nombre del docker-compose.yml a recuperar (en la carpeta backups)?" NAME
    fi

  # Se restaura la versión original del proyecto
  elif [[ $CASO == "original" ]]; then
    NAME=$(grep ^BK_NAME_DOCKER_COMPOSE_ORIGINAL= $FILE_CONF | cut -d'=' -f2)

  else
    echo "ERROR ::: --restore-docker-compose requiere 'last' [último backup creado], 'name' [nombre del backup] ó 'original' [original del proyecto 3 maestros y 3 esclavos]."
    exit 1
  fi

  echo "INFO ::: Se inicia proceso de restaurar docker-compose.yml: $2."
  $DIR_BINS/gestionar_backup.sh "restaurar" "$NAME" # $ACCION[crear|restaurar] $NOMBRE[OPTIONAL->$ACCION="crear"]

}


verificar_valor_decimal(){
  # ARG $VALOR

  VALOR=$1
  if [[ ! $VALOR =~ ^[1-9]$ ]]; then
    echo "ERROR ::: El valor para la propiedad solicitada debe estar entre 1 y 9"
    echo "1"
  fi
  echo "0"
}


configurar_propiedad(){
  # ARGs $CASO[MAX_MASTER|MAX_SLAVE|SYNC|TEST|SERVICES_NAME|HOST_NAME|TIMETOUT|REPLICA_COUNT|MODE_GRP|USE_ROUTER|SET_M_LAYER] $VALOR $VERIFICADO[1|0] $TIPO[MASTER|SLAVE]
  # En caso de no PASAR $CASO ó $VALOR se le pedirá al usuario. En caso de verificado se asume que no.

  CASO=$1
  VALOR=$2
  VERIFICADO=$3
  TIPO=$4

  OPT_CASOS="[MAX_MASTER|MAX_SLAVE|SYNC|TEST|SERVICES_NAME|HOST_NAME|TIMETOUT|REPLICA_COUNT|MODE_GRP|USE_ROUTER|SET_M_LAYER]"
  if [[ -z $VERIFICADO ]]; then
    VERIFICADO=0
  fi
  
  if [[ -z $CASO ]]; then
    read -p "¿Qué propiedad desea modificar? $OPT_CASOS: " CASO
    CASO=${CASO^^}
    if [[ $CASO == "MAX_MASTER" ]] | [[ $CASO == "MAX_SLAVE" ]]; then
      OPT_VALORES="Valores aceptados: 1-9"
    elif [[ $CASO == "TEST" ]] || [[ $CASO == "USE_ROUTER" ]] || [[ $CASO == "SET_M_LAYER" ]]; then
      OPT_VALORES="Valores aceptados: 0 | 1"
    elif [[ $CASO == "HOST_NAME" ]] || [[ $CASO == "SERVICES_NAME" ]]; then
      OPT_VALORES="Valores aceptados: cualquier cadena siempre y cuando termine con un guión bajo. Por ejemplo: \"master_host_\""
    elif [[ $CASO == "SYNC" ]]; then
      OPT_VALORES="Valores aceptados: \"async\" | \"semi-sync\" | \"sync\""
    elif [[ $CASO == "MODE_GRP" ]]; then
      OPT_VALORES="Valores aceptados: \"single\" | \"multi\""
    elif [[ $CASO == "REPLICA_COUNT" ]]; then
      OPT_VALORES="Valores aceptados:  1-9 (según cantidad de nodos)"
    elif [[ $CASO == "TIMETOUT" ]]; then
      OPT_VALORES="Valores aceptados: Valores aceptados:  10000 - 4294967295"
    else
      echo "ERROR ::: Pasó un CASO no válido ($CASO). Las opciones válidas son: $OPT_CASOS."
      exit 1
    fi
  fi

  if [[ -z $VALOR ]]; then
    read -p "¿Qué valor desea aplicar? $OPT_VALORES: " VALOR
  fi

  if [[ $CASO == "MAX_MASTER" ]]; then
    if [[ $VERIFICADO -eq 0 ]] && [[ $(verificar_valor_decimal "$VALOR") -eq 1 ]]; then
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "MAX_MASTER" "$VALOR" "$FILE_CONF" "No se pudo modificar MAX_MASTER en $FILE_CONF" # $STDOUT $PROPIEDAD $VALOR_ACTUALIZAR $PATH[OPTIONAL] $MSG_ERROR[IGNORAR ERROR :::] 
   
  elif [[ $CASO == "MAX_SLAVE" ]]; then
    if [[ $VERIFICADO -eq 0 ]] && [[ $(verificar_valor_decimal "$VALOR") -eq 1 ]]; then
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "MAX_SLAVE" "$VALOR" "$FILE_CONF" "No se pudo modificar MAX_SLAVE en $FILE_CONF"

  elif [[ $CASO == "TEST" ]]; then
    if [[ $VERIFICADO -eq 0 ]] && [[ $VALOR -ne 0 ]] && [[ $VALOR -ne 1 ]]; then
      echo "ERROR ::: Para configurar TEST debe pasar un valor entre 0 y 1!"
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "TEST_SERVICES" "$VALOR" "$FILE_CONF" "No se pudo modificar TEST_SERVICES en $FILE_CONF" 
    
  elif [[ $CASO == "TIMETOUT" ]]; then
    if [[ $VERIFICADO -eq 0 ]]; then
      if [[ $VALOR -lt 10000 ]]; then
        echo "ERROR ::: Para configurar TIMETOUT debe pasar un valor entre mayór o igual a 10000!"
        exit 1
      elif [[ $VALOR -gt 4294967295 ]]; then
        echo "ERROR ::: Para configurar TIMETOUT debe pasar un valor menor que 4294967295!"
        exit 1
      fi
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "SET_TIMEOUT" "$VALOR" "$FILE_CONF" "No se pudo modificar SET_TIMEOUT en $FILE_CONF"

  elif [[ $CASO == "REPLICA_COUNT" ]]; then
    if [[ $VERIFICADO -eq 0 ]] && [[ $VALOR -lt 1 ]]; then
      echo "ERROR ::: Para configurar REPLICA_COUNT debe pasar un valor entre mayor a 1!"
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "SET_REPLICA_COUNT" "$VALOR" "$FILE_CONF" "No se pudo modificar SET_REPLICA_COUNT en $FILE_CONF"

  elif [[ $VERIFICADO -eq 0 ]] && [[ $CASO == "SERVICES_NAME" ]] || [[ $CASO == "HOST_NAME" ]]; then
    echo "IMPORTANTE ::: El $CASO debe definirse en el docker-compose.yml (en su correspondiente sección), anteriormente debe haber formateado los servicios."
    echo "ADEMAS EL NOMBRE DEL $CASO debe estar finalizado con '_'. Por ejemplo: 'mysql_proyecto_replicate_master_' ya que la lógica del proyecto se basa en esa premisa."

    if [[ -z $TIPO ]]; then
      read -p "¿Para que tipo de nodo desea? [MASTER|SLAVE]: " TIPO
    fi

    TIPO=${TIPO^^}

    if [[ $CASO == "SERVICES_NAME" ]]; then 
      if [[ $TIPO == "MASTER" ]]; then
        $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "SERVICES_NAME_MASTER" "$VALOR" "$FILE_CONF" "No se pudo modificar SERVICES_NAME_MASTER en $FILE_CONF"

      elif [[ $TIPO == "SLAVE" ]]; then
        $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "SERVICES_NAME_SLAVE" "$VALOR" "$FILE_CONF" "No se pudo modificar SERVICES_NAME_SLAVE en $FILE_CONF"

      else
        echo "ERROR ::: No pasó un tipo válido (MASTER ó SLAVE)"
        exit 1
      fi

    elif [[ $CASO == "HOST_NAME" ]]; then 
      if [[ $TIPO == "MASTER" ]]; then
        $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "HOST_MASTER" "$VALOR" "$FILE_CONF" "No se pudo modificar HOST_MASTER en $FILE_CONF"

      elif [[ $TIPO == "SLAVE" ]]; then
        $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "HOST_SLAVE" "$VALOR" "$FILE_CONF" "No se pudo modificar HOST_SLAVE en $FILE_CONF"

      else
        echo "ERROR ::: No pasó un tipo válido (MASTER ó SLAVE)"
        exit 1
      fi
    fi

  elif [[ $CASO == "SYNC" ]]; then
    VALOR=${VALOR,,}
    echo "IMPORTANTE ::: Debe realizar este paso luego de haber formateado los servicios, ya que ./ejecutar_proyecto [-D|-d] establece SYNC en 'async'."

    if [[ $VERIFICADO -eq 0 ]] && [[ $VALOR != "sync" ]] && [[ $VALOR != "semi-sync" ]] && [[ $VALOR != "async" ]]; then
      echo "ERROR ::: Para la propiedad $CASO solo se acepta los valores: sync, semi-sync y async. Vuelva a intentarlo."
      exit 1
    fi
    
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "TYPE_SYNC" "$VALOR" "$FILE_CONF" "No se pudo modificar TYPE_SYNC en $FILE_CONF"


  elif [[ $CASO == "MODE_GRP" ]]; then
    VALOR=${VALOR,,}
    if [[ $VERIFICADO -eq 0 ]] && [[ $VALOR != "single" ]] && [[ $VALOR != "multi" ]]; then
      echo "ERROR ::: Para la propiedad $CASO solo se acepta los valores: \"single\" y \"multi\". Vuelva a intentarlo."
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "TYPE_REP_GRP" "$VALOR" "$FILE_CONF" "No se pudo modificar TYPE_REP_GRP en $FILE_CONF"

  elif [[ $CASO == "USE_ROUTER" ]]; then

    if [[ $VERIFICADO -eq 0 ]] && [[ $VALOR -ne 0 ]] && [[ $VALOR -ne 1 ]]; then
      echo "ERROR ::: Para configurar $CASO debe pasar 0 ó 1!"
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "USE_MYSQL_ROUTER" "$VALOR" "$FILE_CONF" "No se pudo modificar USE_MYSQL_ROUTER en $FILE_CONF"


  elif [[ $CASO == "SET_M_LAYER" ]]; then

    if [[ $VERIFICADO -eq 0 ]] && [[ $VALOR -ne 0 ]] && [[ $VALOR -ne 1 ]]; then
      echo "ERROR ::: Para configurar $CASO debe pasar un valor entre 0 y 1!"
      exit 1
    fi

    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "AUTOMATICALLY_START_MONITORING_LAYER" "$VALOR" "$FILE_CONF" "No se pudo modificar AUTOMATICALLY_START_MONITORING_LAYER en $FILE_CONF"

  else
    echo "ERROR ::: Pasó un CASO no válido ($CASO). Las opciones válidas son: $OPT_CASOS."
    exit 1
  fi

  echo "INFO ::: Se procesó la solicitud con éxito!"
}


procesar_flag() {
  while [[ $# -gt 0 ]]; do
      case "$1" in
          --add-master)
              if [[ $2 =~ ^[1-9]$ ]]; then
                  echo "INFO ::: Se inicia proceso de agregar $2 nodo(s\) maestro(s\)."
                  PUEDE_AGREGAR=$(calcular_nodos_maximos_a_agregar "$MASTER_CREADOS")
                  CANT=$(retornar_cantidad_garantizada_a_agregar "$2" "$PUEDE_AGREGAR")  
                  if [[ -z $CANT ]]; then
                    echo "ERROR ::: Hubo un problema a procesar la cantidad a agregar, deberá proporcionarlo nuevamente de forma manual..."
                  fi
                  agregar_servicio "1" "$CANT"  # $ES_MAESTRO[0|1] $CANT[OPTIONAL]
                  shift 2
              else
                  echo "ERROR ::: --add-master requiere un número entre 1 y 9."
                  exit 1
              fi
              ;;
          --add-slave)
              if [[ $2 =~ ^[1-9]$ ]]; then
                  echo "INFO ::: Se inicia proceso de agregar $2 nodo(s\) esclavo(s\)."
                  PUEDE_AGREGAR=$(calcular_nodos_maximos_a_agregar "$SLAVES_CREADOS")
                  CANT=$(retornar_cantidad_garantizada_a_agregar "$2" "$PUEDE_AGREGAR")  
                  if [[ -z $CANT ]]; then
                    echo "ERROR ::: Hubo un problema a procesar la cantidad a agregar, deberá proporcionarlo nuevamente de forma manual..."
                  fi
                  agregar_servicio "0" "$CANT"  # $ES_MAESTRO[0|1] $CANT[OPTIONAL]
                  shift 2
              else
                  echo "ERROR ::: --add-slave requiere un número entre 1 y 9."
                  exit 1
              fi
              ;;
          --remove-master)
              if [[ $2 =~ ^[1-9]$ ]]; then
                  echo "INFO ::: Se inicia el proceso de eliminar $2 nodo(s\) maestro(s\)."
                  eliminar_nodo "1" "$2" # $ES_MAESTRO $CANT
                  shift 2
              else
                  echo "ERROR ::: --remove-master requiere un número entre 1 y 9."
                  exit 1
              fi
              ;;
          --remove-slave)
              if [[ $2 =~ ^[1-9]$ ]]; then
                  echo "INFO ::: Se inicia el proceso de eliminar $2 nodo(s\) esclavo(s\)."
                  eliminar_nodo "0" "$2" # $ES_MAESTRO $CANT
                  shift 2
              else
                  echo "ERROR ::: --remove-slave requiere un número entre 1 y 9."
                  exit 1
              fi
              ;;
          --restore-docker-compose)
              # Se obtiene el último bk creado
              if [[ $2 == "last" ]]; then
                NAME=$(grep ^BK_NAME_DOCKER_COMPOSE_LAST= $FILE_CONF | cut -d'=' -f2)
                shift 2

              # Se obtiene el nombre del archivo
              elif [[ $2 == "name" ]]; then
                if [[ -z $3 ]]; then
                  echo "ERROR ::: --restore-docker-compose 'name' requiere un nombre de backup. Por ejemplo --restore-docker-compose \"docker-compose_ORIGINAL.yml\"."
                  exit 1
                fi
                NAME=$3
                shift 3

              # Se restaura la versión original del proyecto
              elif [[ $2 == "original" ]]; then
                NAME=$(grep ^BK_NAME_DOCKER_COMPOSE_ORIGINAL= $FILE_CONF | cut -d'=' -f2)
                shift 2

              else
                echo "ERROR ::: --restore-docker-compose requiere 'last' [último backup creado], 'name' [nombre del backup] ó 'original' [original del proyecto 3 maestros y 3 esclavos]."
                exit 1
              fi

              echo "INFO ::: Se inicia proceso de restaurar docker-compose.yml: $2."
              $DIR_BINS/gestionar_backup.sh "restaurar" "$NAME" # $ACCION[crear|restaurar] $NOMBRE[OPTIONAL->$ACCION="crear"]
              
              ;;
          --conf)
              shift
              case "$1" in
                  --set-max-master)
                      if [[ $2 =~ ^[1-9]$ ]]; then
                          echo "INFO ::: Se establece el máximo de nodos maestros a: $2."
                          configurar_propiedad "MAX_MASTER" "$2" "1" # $CASO[MAX-MASTER|MAX_SLAVE|SYNC|TEST|SERVICES_NAME|HOST_NAME|TIMETOUT|REPLICA_COUNT|MODE_GRP|USE_ROUTER|SET_M_LAYER] $VALOR $VERIFICADO[1|0] $TIPO[OPTIONAL->MASTER|SLAVE]
                          shift 2
                      else
                          echo "ERROR ::: --set-max-master requiere un número entre 1 y 9."
                          exit 1
                      fi
                      ;;
                  --set-max-slave)
                      if [[ $2 =~ ^[1-9]$ ]]; then
                          echo "INFO ::: Se establece el máximo de nodos esclavos a: $2."
                          configurar_propiedad "MAX_SLAVE" "$2" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-max-slave requiere un número entre 1 y 9."
                          exit 1
                      fi
                      ;;
                  --set-sync)
                      if [[ $2 == "async" || $2 == "semi-sync" || $2 == "sync" ]]; then
                          echo "INFO ::: Se establece el nivel de sincronización a: $2."
                          configurar_propiedad "SYNC" "$2" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-sync requiere 'async', 'semi-sync' o 'sync'."
                          exit 1
                      fi
                      ;;
                  --set-test)
                      if [[ $2 == "0" || $2 == "1" ]]; then
                          echo "INFO ::: Se establece el la nueva opción de test a: $2."
                          configurar_propiedad "TEST" "$2" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-test requiere '0' o '1'."
                          exit 1
                      fi
                      ;;
                  --set-services-name-master)
                      if [[ -n $2 ]]; then
                          echo "INFO ::: Se establece el nombre de los servicio maestro: $2."
                          configurar_propiedad "SERVICES_NAME" "$2" "1" "MASTER"
                          shift 2
                      else
                          echo "ERROR ::: --set-services-name-master requiere un nombre."
                          exit 1
                      fi
                      ;;
                  --set-services-name-slave)
                      if [[ -n $2 ]]; then
                          echo "INFO ::: Se establece el nombre de los servicio esclavos a: $2."
                          configurar_propiedad "SERVICES_NAME" "$2" "1" "SLAVE"
                          shift 2
                      else
                          echo "ERROR ::: --set-services-name-slave requiere un nombre."
                          exit 1
                      fi
                      ;;
                  --set-host-name-master)
                      if [[ -n $2 ]]; then
                          echo "INFO ::: Se establece el nuevo nombre de host para los maestro a: $2."
                          configurar_propiedad "HOST_NAME" "$2" "1" "MASTER"
                          shift 2
                      else
                          echo "ERROR ::: --set-host-name-master requiere un nombre."
                          exit 1
                      fi
                      ;;
                  --set-host-name-slave)
                      if [[ -n $2 ]]; then
                          echo "INFO ::: Se establece el nuevo nombre de los host esclavos a: $2."
                          configurar_propiedad "HOST_NAME" "$2" "1" "SLAVE"

                          shift 2
                      else
                          echo "ERROR ::: --set-host-name-slave requiere un nombre."
                          exit 1
                      fi
                      ;;
                  --set-timeout)
                      if [[ $2 =~ ^[1-9][0-9]{3,}$ ]]; then
                          echo "INFO ::: Se establece el timeout para nivel de sincronización semi-sync o sync en: $2."
                          configurar_propiedad "TIMETOUT" "$2" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-timeout requiere un número mayor o igual a 10000."
                          exit 1
                      fi
                      ;;
                  --set-replica-count)
                      if [[ $2 =~ ^[1-9]$ ]]; then
                          echo "INFO ::: Se establece replica count para nivel de sincronización semi-sync o sync en: $2."
                          configurar_propiedad "REPLICA_COUNT" "$2" "0"
                          shift 2
                      else
                          echo "ERROR ::: --set-replica-count requiere un número entre 1 y 9."
                          exit 1
                      fi
                      ;;
                  --set-type-rep-group) #   
                      VALOR=$2  
                      VALOR=${VALOR,,}
                      if [[ $VALOR == "single" ]] || [[ $VALOR == "multi" ]]; then
                          echo "INFO ::: Se establece el modo de replicación en grupo a: $VALOR."
                          configurar_propiedad "MODE_GRP" "$VALOR" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-type-rep-group requiere 'single' o 'multi'."
                          exit 1
                      fi
                      ;;
                  --set-use-mysql-router)
                      if [[ $2 == "0" || $2 == "1" ]]; then
                          echo "INFO ::: Se establece el la nueva opción de USE_MYSQL_ROUTER a: $2."
                          configurar_propiedad "USE_ROUTER" "$2" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-use-mysql-router '0' o '1'."
                          exit 1
                      fi
                      ;;
                  --set-start-monitoring-layer)
                      if [[ $2 == "0" || $2 == "1" ]]; then
                          echo "INFO ::: Se establece el la nueva opción de la interación de la capa de monitoreo a: $2."
                          configurar_propiedad "SET_M_LAYER" "$2" "1"
                          shift 2
                      else
                          echo "ERROR ::: --set-start-monitoring-layer '0' o '1'."
                          exit 1
                      fi
                      ;;

                  *)
                      echo "ERROR ::: Opción no válida en --conf."
                      $DIR_BINS/usage_modificar_proyecto.sh
                      exit 1
                      ;;
              esac
              ;;
          *)
              echo "ERROR ::: Flag no reconocido: $1."
              $DIR_BINS/usage_modificar_proyecto.sh
              exit 1
              ;;
      esac
  done
}


## Variables Globales

# Directorio del Proyecto
DIR_PROYECTO=$(dirname "$(realpath "$0")")

DIR_UTILS=$DIR_PROYECTO/utils
DIR_BINS=$DIR_UTILS/bins

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

# Nombre de los host y servicios utilizados
HOST_MASTER=$(grep ^HOST_MASTER= $FILE_CONF | cut -d'=' -f2)
HOST_SLAVE=$(grep ^HOST_SLAVE= $FILE_CONF | cut -d'=' -f2)

SERVICES_NAME_MASTER=$(grep ^SERVICES_NAME_MASTER= $FILE_CONF | cut -d'=' -f2)
SERVICES_NAME_SLAVE=$(grep ^SERVICES_NAME_SLAVE= $FILE_CONF | cut -d'=' -f2)

# Cantidad de servicios creados ó definidos en docker-compose
MASTER_CREADOS=$(grep ^MASTER_CREADOS= $FILE_CONF | cut -d'=' -f2)
SLAVES_CREADOS=$(grep ^SLAVES_CREADOS= $FILE_CONF | cut -d'=' -f2)

# MAX cantidad de nodos definidos para su uso
MAX_MASTER=$(grep ^MAX_MASTER= $FILE_CONF | cut -d'=' -f2)
MAX_SLAVE=$(grep ^MAX_SLAVE= $FILE_CONF | cut -d'=' -f2)

# Información de los últimos nods
ULTIMO_PUERTO_MAESTRO=$(grep ^ULTIMO_PUERTO_MAESTRO= $FILE_CONF | cut -d'=' -f2)
ULTIMO_PUERTO_ESCLAVO=$(grep ^ULTIMO_PUERTO_ESCLAVO= $FILE_CONF | cut -d'=' -f2)
ULTIMO_SERVER_ID_MAESTRO=$(grep ^ULTIMO_SERVER_ID_MAESTRO= $FILE_CONF | cut -d'=' -f2)
ULTIMO_SERVER_ID_ESCLAVO=$(grep ^ULTIMO_SERVER_ID_ESCLAVO= $FILE_CONF | cut -d'=' -f2)


if [[ $# -eq 0 ]]; then
  $DIR_BINS/options.sh
  read -p "Opción: " OPCION
  case $OPCION in
    0) exit 0 ;;
    1) agregar_servicio "1" ;; # $ES_MAESTRO[0|1] 
    2) agregar_servicio "0" ;;
    3) eliminar_nodo "1" ;; # $ES_MAESTRO[0|1] 
    4) eliminar_nodo "0" ;;	
    5) restaurar_docker_compose ;; 
    6) configurar_propiedad  ;;
    *) echo "Opción no válida." ;;
  esac

else
    procesar_flag "$@"
fi

