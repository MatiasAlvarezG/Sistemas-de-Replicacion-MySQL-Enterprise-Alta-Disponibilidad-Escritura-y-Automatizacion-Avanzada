FROM mysql:8.4.3

RUN mkdir -p /scripts/{sql,bash,js}

# my.cnf vanilla (solo con agregado del plugin de semi-sync)
COPY ./data/mysql/conf/vanilla/agregado_plugin_semi_sync/my.cnf /etc/my.cnf

# Se carga los correspondientes scripts
COPY ./data/mysql/scripts/sql/master /scripts/sql
COPY ./data/mysql/scripts/sql/general /scripts/sql
COPY ./data/mysql/scripts/js/master /scripts/js
COPY ./data/mysql/scripts/bash/master /scripts/bash

