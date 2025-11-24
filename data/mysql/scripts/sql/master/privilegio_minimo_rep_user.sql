-- El user rep_user solo puede hacer consultas del tipo SELECT
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'rep_user'@'%';
GRANT SELECT ON *.* TO 'rep_user'@'%';
FLUSH PRIVILEGES; 