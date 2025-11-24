FROM prom/prometheus:v3.2.0

# Se carga la configuración
# Se hace de esta forma para evitar editar la configuración del proyecto.
# Es decir, para evitar crear un volumen bind mount y que cualquier cambio erroneo genere un problema
# se copia directamente el archivo
COPY ./data/prometheus/conf/prometheus.yml /etc/prometheus/prometheus.yml
