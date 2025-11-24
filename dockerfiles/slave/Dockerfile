FROM mysql:8.4.3

# Se crea la carpeta necesarias par almacenar los scripts
RUN mkdir -p /scripts/{sql,bash,js}

# Se copian los scripts a su correspondiente carpeta
COPY ./data/mysql/scripts/sql/slave /scripts/sql
COPY ./data/mysql/scripts/sql/general /scripts/sql
COPY ./data/mysql/scripts/js /scripts/js
COPY ./data/mysql/scripts/bash/slave /scripts/bash

