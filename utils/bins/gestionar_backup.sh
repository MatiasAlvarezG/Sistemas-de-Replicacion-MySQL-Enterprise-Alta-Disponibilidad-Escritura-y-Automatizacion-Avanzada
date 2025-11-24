#!/bin/bash

# gestionar_backup.sh
# ARGs $ACCION[crear|restaurar] $NOMBRE[OPTIONAL->$ACCION="restaurar"] 
# Si $ACCION es "restaurar" y no se pasa un $NOMBRE entonces se asume que es "LAST"

crear_backup() {    
  if [[ ! -f "$DIR_PROYECTO/docker-compose.yml" ]]; then
    echo "ERROR: El archivo '$DIR_PROYECTO/docker-compose.yml' no existe."
    exit 1
  fi

  if [[ ! -d $DIR_BACKUP ]]; then
    mkdir -p "$DIR_BACKUP"
  fi

  # Se obtiene la fecha y hora actual en formato AAAAMMDDHHMMSS
  fecha_hora=$(date +"%Y%m%d%H%M%S")

  # Se crea el nombre del archivo
  nombre_sin_extension=docker-compose_"$fecha_hora"
  nombre_backup=$nombre_sin_extension.yml

  # Se crea el bk
  cp "$DIR_PROYECTO/docker-compose.yml" "$DIR_BACKUP/$nombre_backup"

  if [[ $? -eq 0 ]]; then
    echo "INFO ::: Copia de seguridad de docker-compose.yml creada: $DIR_BACKUP/$nombre_backup"

    TEMPLATE="
#### [INSERTAR NUEVOS BACKUP DESDE AQUI] ####
----------------------------------------------------------------------------------
LAST
----------------------------------------------------------------------------------
BK_NAME_DOCKER_COMPOSE_LAST=$nombre_backup
BK_LAST_DF_ULTIMO_PUERTO_MAESTRO=$ULTIMO_PUERTO_MAESTRO
BK_LAST_DF_ULTIMO_PUERTO_ESCLAVO=$ULTIMO_PUERTO_ESCLAVO
BK_LAST_DF_ULTIMO_SERVER_ID_MAESTRO=$ULTIMO_SERVER_ID_MAESTRO
BK_LAST_DF_ULTIMO_SERVER_ID_ESCLAVO=$ULTIMO_SERVER_ID_ESCLAVO
BK_LAST_DF_SLAVES_CREADOS=$SLAVES_CREADOS
BK_LAST_DF_MASTER_CREADOS=$MASTER_CREADOS
BK_LAST_DF_SERVICES_NAME_MASTER=$SERVICES_NAME_MASTER
BK_LAST_DF_SERVICES_NAME_SLAVE=$SERVICES_NAME_SLAVE
BK_LAST_DF_HOST_MASTER=$HOST_MASTER
BK_LAST_DF_HOST_SLAVE=$HOST_SLAVE
##################################################################################
"

    # Se obtiene el nombre del último backup (es decir un LAST)
    ultimo_backup=$(grep '^BK_NAME_DOCKER_COMPOSE_LAST=' "$FILE_BK" | cut -d'=' -f2)

    # Si existe un último backup, solo se renombra sus propiedades ("_LAST" se cambia por "_{fecha_de_bk}_")
    if [[ -n $ultimo_backup ]]; then
      # Se extrae la fecha y hora del último backup
      fecha_hora_ultimo=$(echo "$ultimo_backup" | sed 's/docker-compose_\(.*\)\.yml/\1/')


     ## Se cambia el nombre LAST por el nombre de backup
      NOMBRE=$ultimo_backup
      sed -i "s/^LAST$/$NOMBRE/" "$FILE_BK"

      # Se renombra las propiedades del último backup
      sed -i -E "s/LAST/${fecha_hora_ultimo}/g" "$FILE_BK" 
    fi

    # Se agrega el servicio al docker-compose.yml
    sed -i "/#### \[INSERTAR NUEVOS BACKUP DESDE AQUI\] ####/ {
        r /dev/stdin
        d
    }" $FILE_BK <<< "$TEMPLATE"

    # Se almacena en conf.dat la nueva información:
    $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "BK_NAME_DOCKER_COMPOSE_LAST" "$nombre_backup" "$FILE_CONF" "No se pudo modificar BK_NAME_DOCKER_COMPOSE_LAST en $FILE_BK"

  else
    echo "ERROR ::: No se pudo crear la copia de seguridad."
    exit 1
  fi
}


restaurar_backup() {
  archivo_backup=$1

  # Se verifica si el archivo de backup existe
  if [[ ! -f "$DIR_BACKUP/$archivo_backup" ]]; then
      echo "ERROR: El archivo de backup '$DIR_BACKUP/$archivo_backup' no existe."
      exit 1
  fi

  # Se copia el archivo de backup sobre el archivo original
  echo "Reemplazando docker-compose.yml por $archivo_backup"
  cp "$DIR_BACKUP/$archivo_backup" "$DIR_PROYECTO/docker-compose.yml"

  if [[ $? -eq 0 ]]; then
    echo "Restaurando propiedades que se desprenedn del $archivo_backup en conf.dat"

    # Se verifica si los MAX_MASTER y MAX_SLAVE (de conf.dat NO bk.dat) superan a la cantidad de maestros y esclavos recuperados
    MAX_MASTER=$(grep '^MASTER_CREADOS=' $FILE_CONF | cut -d'=' -f2)
    MAX_SLAVE=$(grep '^SLAVES_CREADOS=' $FILE_CONF | cut -d'=' -f2)

    propiedades=(
      "ULTIMO_PUERTO_MAESTRO=$ULTIMO_PUERTO_MAESTRO"
      "ULTIMO_PUERTO_ESCLAVO=$ULTIMO_PUERTO_ESCLAVO"
      "ULTIMO_SERVER_ID_MAESTRO=$ULTIMO_SERVER_ID_MAESTRO"
      "ULTIMO_SERVER_ID_ESCLAVO=$ULTIMO_SERVER_ID_ESCLAVO"
      "SLAVES_CREADOS=$SLAVES_CREADOS"
      "MASTER_CREADOS=$MASTER_CREADOS"
      "MAX_MASTER=$MAX_MASTER"
      "MAX_SLAVE=$MAX_SLAVE"
      "SERVICES_NAME_MASTER=$SERVICES_NAME_MASTER"
      "SERVICES_NAME_SLAVE=$SERVICES_NAME_SLAVE"
      "HOST_MASTER=$HOST_MASTER"
      "HOST_SLAVE=$HOST_SLAVE"
    )

    for propiedad in "${propiedades[@]}"; do
      clave=$(echo "$propiedad" | cut -d'=' -f1)
      valor=$(echo "$propiedad" | cut -d'=' -f2)
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "0" "$clave" "$valor" "$FILE_CONF" "No se pudo modificar $clave en $FILE_BK"
    done


    if [[ -z $MAX_MASTER ]] || [[ $MAX_MASTER -gt $MASTER_CREADOS ]]; then
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "MAX_MASTER" "$MASTER_CREADOS" "$FILE_CONF" "No se pudo modificar MAX_MASTER en $FILE_CONF"
    fi

    if [[ -z $MAX_SLAVE ]]|| [[ $MAX_SLAVE -gt $SLAVES_CREADOS ]]; then
      $DIR_BINS/actualizar_propiedad_en_caso_exitoso.sh "$?" "MAX_SLAVE" "$SLAVES_CREADOS" "$FILE_CONF" "No se pudo modificar MAX_MASTER en $FILE_CONF"
    fi

    echo "INFO ::: Archivo restaurado!"

  else
    echo "ERROR ::: No se pudo restaurar el archivo."
    exit 1
  fi
}

# Argumentos
accion=$1

# Puede obviarse si solo es crear el backup
archivo=$2

DIR_BINS=$(dirname "$(realpath "$0")")
DIR_UTILS=$DIR_BINS/..

# Directorio del Proyecto
DIR_PROYECTO=$DIR_UTILS/..

# Directorio de backups
DIR_BACKUP=$DIR_PROYECTO/backups
FILE_BK=$DIR_BACKUP/bk.dat

# Directorio y archivo de configuración
DIR_CONF=$DIR_PROYECTO/data/mysql/conf
FILE_CONF=$DIR_CONF/conf.dat

## Se obtienen los valores de cada propiedad según su naturaleza

# [CREAR] Como se va a crear un bk se consiguen los valores a almacenar en las propiedades relacionadas al último bk de conf.dat
if [[ $accion == "crear" ]]; then
  # Nombre de los servicios en docker
  SERVICES_NAME_SLAVE=$(grep '^SERVICES_NAME_SLAVE=' $FILE_CONF | cut -d'=' -f2)
  SERVICES_NAME_MASTER=$(grep '^SERVICES_NAME_MASTER=' $FILE_CONF | cut -d'=' -f2)

  # Host de los servicios
  HOST_MASTER=$(grep '^HOST_MASTER=' $FILE_CONF | cut -d'=' -f2)
  HOST_SLAVE=$(grep '^HOST_SLAVE=' $FILE_CONF | cut -d'=' -f2)

  # Cantidad de servicios creados de esclavos y maestros
  MASTER_CREADOS=$(grep '^MASTER_CREADOS=' $FILE_CONF | cut -d'=' -f2)
  SLAVES_CREADOS=$(grep '^SLAVES_CREADOS=' $FILE_CONF | cut -d'=' -f2)

  # Puertos
  ULTIMO_PUERTO_MAESTRO=$(grep '^ULTIMO_PUERTO_MAESTRO=' $FILE_CONF | cut -d'=' -f2)
  ULTIMO_PUERTO_ESCLAVO=$(grep '^ULTIMO_PUERTO_ESCLAVO=' $FILE_CONF | cut -d'=' -f2)

  # Server-id
  ULTIMO_SERVER_ID_MAESTRO=$(grep '^ULTIMO_SERVER_ID_MAESTRO=' $FILE_CONF | cut -d'=' -f2)
  ULTIMO_SERVER_ID_ESCLAVO=$(grep '^ULTIMO_SERVER_ID_ESCLAVO=' $FILE_CONF | cut -d'=' -f2)

# [RESTAURAR] Se restaura un docker-compose en /backups, se utiliza la información de bk.dat de la misma carpeta
elif [[ $accion == "restaurar" ]]; then

  NOMBRE_ARCHIVO_ORIGINAL=$(grep '^BK_NAME_DOCKER_COMPOSE_ORIGINAL=' $FILE_CONF | cut -d'=' -f2)
  if [[ -z $NOMBRE_ARCHIVO_ORIGINAL ]]; then
    NOMBRE_ARCHIVO_ORIGINAL=docker-compose_ORIGINAL.yml
  fi

  # [ORIGINAL] Se quiere restaurar a valores originales
  if [[ $archivo == "$NOMBRE_ARCHIVO_ORIGINAL" ]]; then
    SERVICES_NAME_SLAVE=$(grep '^BK_ORIGINAL_DF_SERVICES_NAME_SLAVE=' $FILE_BK | cut -d'=' -f2)
    SERVICES_NAME_MASTER=$(grep '^BK_ORIGINAL_DF_SERVICES_NAME_MASTER=' $FILE_BK | cut -d'=' -f2)
    HOST_MASTER=$(grep '^BK_ORIGINAL_DF_HOST_MASTER=' $FILE_BK | cut -d'=' -f2)
    HOST_SLAVE=$(grep '^BK_ORIGINAL_DF_HOST_SLAVE=' $FILE_BK | cut -d'=' -f2)
    MASTER_CREADOS=$(grep '^BK_ORIGINAL_DF_MASTER_CREADOS=' $FILE_BK | cut -d'=' -f2)
    SLAVES_CREADOS=$(grep '^BK_ORIGINAL_DF_SLAVES_CREADOS=' $FILE_BK | cut -d'=' -f2)
    ULTIMO_PUERTO_MAESTRO=$(grep '^BK_ORIGINAL_DF_ULTIMO_PUERTO_MAESTRO=' $FILE_BK | cut -d'=' -f2)
    ULTIMO_PUERTO_ESCLAVO=$(grep '^BK_ORIGINAL_DF_ULTIMO_PUERTO_ESCLAVO=' $FILE_BK | cut -d'=' -f2)
    ULTIMO_SERVER_ID_MAESTRO=$(grep '^BK_ORIGINAL_DF_ULTIMO_SERVER_ID_MAESTRO=' $FILE_BK | cut -d'=' -f2)
    ULTIMO_SERVER_ID_ESCLAVO=$(grep '^BK_ORIGINAL_DF_ULTIMO_SERVER_ID_ESCLAVO=' $FILE_BK | cut -d'=' -f2)

  # [LAST BACKUP]
  else
    ES_LAST=$(grep '^BK_NAME_DOCKER_COMPOSE_LAST=' $FILE_BK | cut -d'=' -f2)
    FECHA_BK=$(echo "$archivo" | sed 's/docker-compose_\(.*\)\.yml/\1/')

    if [[ $archivo == "$ES_LAST" ]]; then
      SERVICES_NAME_SLAVE=$(grep '^BK_LAST_DF_SERVICES_NAME_SLAVE=' $FILE_BK | cut -d'=' -f2)
      SERVICES_NAME_MASTER=$(grep '^BK_LAST_DF_SERVICES_NAME_MASTER=' $FILE_BK | cut -d'=' -f2)
      HOST_MASTER=$(grep '^BK_LAST_DF_HOST_MASTER=' $FILE_BK | cut -d'=' -f2)
      HOST_SLAVE=$(grep '^BK_LAST_DF_HOST_SLAVE=' $FILE_BK | cut -d'=' -f2)
      MASTER_CREADOS=$(grep '^BK_LAST_DF_MASTER_CREADOS=' $FILE_BK | cut -d'=' -f2)
      SLAVES_CREADOS=$(grep '^BK_LAST_DF_SLAVES_CREADOS=' $FILE_BK | cut -d'=' -f2)
      ULTIMO_PUERTO_MAESTRO=$(grep '^BK_LAST_DF_ULTIMO_PUERTO_MAESTRO=' $FILE_BK | cut -d'=' -f2)
      ULTIMO_PUERTO_ESCLAVO=$(grep '^BK_LAST_DF_ULTIMO_PUERTO_ESCLAVO=' $FILE_BK | cut -d'=' -f2)
      ULTIMO_SERVER_ID_MAESTRO=$(grep '^BK_LAST_DF_ULTIMO_SERVER_ID_MAESTRO=' $FILE_BK | cut -d'=' -f2)
      ULTIMO_SERVER_ID_ESCLAVO=$(grep '^BK_LAST_DF_ULTIMO_SERVER_ID_ESCLAVO=' $FILE_BK | cut -d'=' -f2)

    # [BK ESPECIFICADO]
    else 
      SERVICES_NAME_SLAVE=$(grep "^BK_${FECHA_BK}_DF_SERVICES_NAME_MASTER=" "$FILE_BK" | cut -d'=' -f2)
      SERVICES_NAME_MASTER=$(grep "^BK_${FECHA_BK}_DF_SERVICES_NAME_SLAVE=" "$FILE_BK" | cut -d'=' -f2)
      HOST_MASTER=$(grep "^BK_${FECHA_BK}_DF_HOST_MASTER=" "$FILE_BK" | cut -d'=' -f2)
      HOST_SLAVE=$(grep "^BK_${FECHA_BK}_DF_HOST_SLAVE=" "$FILE_BK" | cut -d'=' -f2)
      MASTER_CREADOS=$(grep "^BK_${FECHA_BK}_DF_SLAVES_CREADOS=" "$FILE_BK" | cut -d'=' -f2)
      SLAVES_CREADOS=$(grep "^BK_${FECHA_BK}_DF_MASTER_CREADOS=" "$FILE_BK" | cut -d'=' -f2)
      ULTIMO_PUERTO_MAESTRO=$(grep "^BK_${FECHA_BK}_DF_ULTIMO_PUERTO_MAESTRO=" "$FILE_BK" | cut -d'=' -f2)
      ULTIMO_PUERTO_ESCLAVO=$(grep "^BK_${FECHA_BK}_DF_ULTIMO_PUERTO_ESCLAVO=" "$FILE_BK" | cut -d'=' -f2)
      ULTIMO_SERVER_ID_MAESTRO=$(grep "^BK_${FECHA_BK}_DF_ULTIMO_SERVER_ID_MAESTRO=" "$FILE_BK" | cut -d'=' -f2)
      ULTIMO_SERVER_ID_ESCLAVO=$(grep "^BK_${FECHA_BK}_DF_ULTIMO_SERVER_ID_ESCLAVO=" "$FILE_BK" | cut -d'=' -f2)   
    fi

  fi

fi


case "$accion" in
  crear) crear_backup ;;
  restaurar) restaurar_backup "$archivo" ;;
  *)
    echo "ERROR: Acción no válida. Use 'crear' o 'restaurar'."
    exit 1
    ;;
esac
