// Script para crear cluster inno DB Cluster con la replicacion en grupo ya creada manualmente

// Se crea una conexión con el servidor MySQL master_1
var mysqlSession = mysql.getSession('root:Mysql_p4ssw0rd2025@mysql_master_1:3306')

// Se crea el cluster con la opción 'adoptFromGR' activada
var cluster = dba.createCluster('prodCluster', {adoptFromGR: true});

// Se muestra el estado de cluster
print(cluster.status());
