SET SQL_LOG_BIN=0; 

CREATE USER 'router_user'@'%' IDENTIFIED BY 'router_P4ssw0rd';
GRANT SELECT, REPLICATION CLIENT, CONNECTION_ADMIN, BACKUP_ADMIN ON *.* TO 'router_user'@'%';

GRANT ALL PRIVILEGES ON mysql_innodb_cluster_metadata.* TO 'router_user'@'%';

FLUSH PRIVILEGES;

SET SQL_LOG_BIN=1; 