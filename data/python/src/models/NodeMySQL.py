from os.path import abspath, join, dirname
from sys import path
path.append(abspath(join(dirname(__file__), '../..')))

from mysql.connector import connect, Error
from models.Enums import NodeType
from utils.utils import get_conf


class NodeMySQL:
    '''Clase que encapsula un nodo de MySQL. Permite interactuar con la BD y hacer CRUD.'''

    def __init__(self, 
                 nombre_servicio: str, 
                 host: str, 
                 port: int = 3306, 
                 tipo_nodo: NodeType = NodeType.NORMAL, 
                 enable: bool = False, 
                 version='8.4', region=None):
        self.nombre_servicio = nombre_servicio
        self.host = host
        self.port = port
        self.tipo_nodo = tipo_nodo
        self.version = version
        self.enable = enable
        self.connection = None
        self.region = region 

        if host is None or isinstance(host, str) and host == '':
            raise ValueError('ERROR ::: No fue pasado HOST.')
        
        if nombre_servicio is None:
            raise ValueError('ERROR ::: No fue pasado el nombre del servicio.')



    def __verificar_tabla__(self, tabla:str):
        '''Verifica la tabla'''
        if not isinstance(tabla, str) or tabla not in ['usuarios', 'roles']:
            print(f'ERROR ::: La tabla solicitada ({tabla}) no existe!')
            return False
        return True


    def __verificar_data__(self, data:dict):
        '''Verifica si el argumento data es un diccionario y contiene información'''
        if data is None or not isinstance(data, dict) or (isinstance(data, dict) and len(data)==0):
            print('ERROR ::: El parámetro data debe ser un diccionario y debe contener por lo menos una clave y un valor')
            return False
        return True
    

    def __verificar_tabla_y_datos__(self, tabla:str, data:dict) -> bool:
        '''Verifica si la tabla es válida y la información a proveer a la misma también'''
        return (self.__verificar_tabla__(tabla) == self.__verificar_data__(data)) != False
    

    def conectar(self, force=False, print_msg=True):
        '''Establace la conexión con la base de datos. Puede intentar conectar con force aunque enable sea False.'''
        if self.connection:
            return True

        if self.enable or force:
            try:
                self.connection = connect(
                    host=self.host,
                    port=self.port, 
                    user='root', # get_conf(RUTA_CONF, ['MYSQL_USER'])
                    password='Mysql_p4ssw0rd2025', # get_conf(RUTA_CONF, ['MYSQL_PWD'])
                    database='proyecto_matias_alvarez' # get_conf(RUTA_CONF, ['NAME_DB'])
                )

                if print_msg:
                    print(f'INFO ::: Conexión exitosa {self.nombre_servicio}')

                return True

            except Error as e:
                if print_msg:
                    print(f'ERROR ::: {self.nombre_servicio} -> {str(e)}')
        else:
            if print_msg:
                print('INFO ::: No puede conectarse a la base de datos porque el servicio no fue pasado como activo (enable). Puede intentar pasar el parámetro force=True.')
                

    def desconectar(self, print_msg=True):
        '''Cierra la conexión con la base de datos.'''
        if self.connection:
            self.connection.close()
            self.connection = None
            if print_msg:
                print(f'INFO ::: Desconectado {self.nombre_servicio}')
            return True
        else:
            return False


    def insertar(self, tabla: str, data: dict, print_msg=True) -> bool:
        '''Inserta datos en la base de datos.'''

        if not self.connection:
            if self.conectar() is None:
                return None

        if isinstance(tabla, str):
            tabla = tabla.lower()

        if not self.__verificar_tabla_y_datos__(tabla, data):
            return False
        
        cursor = self.connection.cursor()
        columns = ', '.join(data.keys())
        values = ', '.join(['%s'] * len(data))
        query = f'INSERT INTO {tabla} ({columns}) VALUES ({values})'
        se_inserto=False
        try:
            cursor.execute(query, tuple(data.values()))
            self.connection.commit()
            if print_msg:
                print(f'INFO ::: Se insertó un registro en la tabla {tabla} desde {self.nombre_servicio}')
            se_inserto=True
        except Error as err:
            if print_msg:
                print(f'ERROR ::: Al insertar un dato en la tabla {tabla} -> {err}')
        finally:
            cursor.close()
            return se_inserto


    def consultar(self, query:str=None, tabla:str=None, condicion:str = None, print_msg=True) -> list:
        '''
        Consulta la base de datos.
        Si query es None entonces se hace una consulta total a la tabla especificada.
        Si query no es None entonces se utiliza y se ignora condición y tabla.
        IMPORTANTE: Dada la naturaleza del proyecto no se verifica la query.
        '''
        if not self.connection:
            if self.conectar() is None:
                return None
        
        if isinstance(tabla, str):
            tabla = tabla.lower()

        if query is None and not self.__verificar_tabla__(tabla):
            return None
        
        cursor = self.connection.cursor(dictionary=False)
        if query is None:
            query = f'SELECT * FROM {tabla}'
            if isinstance(condicion, str) and len(condicion)>0:
                query += f' WHERE {condicion}'
        
        try:
            cursor.execute(query)
            resultado = cursor.fetchall()
            if print_msg:
                print(f'INFO ::: Se ejecutó con éxito la query en {self.nombre_servicio}')
            return resultado
        except Error as err:
            if print_msg:
                print(f'ERROR ::: Al hacer una consulta a la tabla {tabla} -> {err}')
            return []
        finally:
            cursor.close()


    def actualizar(self, tabla: str, data: dict, condicion: str, force=False, print_msg=True) -> bool: 
        '''
        Actualiza algún registro en la base de datos.
        Si no se pasa una condición y la variable force como verdadero falla el comando.
        '''
        if not self.connection:
            if self.conectar() is None:
                return None
        
        if isinstance(tabla, str):
            tabla = tabla.lower()

        if not self.__verificar_tabla_y_datos__(tabla=tabla, data=data):
            return False
        
        if condicion is None and not force:
            if print_msg:
                print('INFO ::: No se pasó una condición y la variable force es False. Abortado.')
            return False
        
        cursor = self.connection.cursor()
        clausura = ', '.join([f'{key} = %s' for key in data.keys()])
        query = f'UPDATE {tabla} SET {clausura}'
        se_actualizo = False

        if condicion:
            query =f'{query} WHERE {condicion}'
        
        try:
            cursor.execute(query, tuple(data.values()))
            self.connection.commit()
            if print_msg:
                print(f'INFO ::: Se actualizó la tabla {tabla} en el nodo {self.nombre_servicio}')
            se_actualizo=True
        except Error as err:
            if print_msg:
                print(f'ERROR ::: Al actualizar la tabla {tabla} -> {err}')
        finally:
            cursor.close()
            return se_actualizo

    def eliminar(self, tabla: str, condicion: str, print_msg=True) -> bool:
        '''Elimina datos de la base de datos.'''
        if not self.connection:
            if self.conectar() is None:
                return False
            
        if isinstance(tabla, str):
            tabla = tabla.lower()

        if condicion is None:
            if print_msg:
                print('ERROR ::: Debe pasar la condición para eliminar el o los registros.')
            return False
        
        cursor = self.connection.cursor()
        query = f'DELETE FROM {tabla} WHERE {condicion}'
        se_elimino = False
        try:
            cursor.execute(query)
            self.connection.commit()
            if print_msg:
                print(f'INFO ::: Se eliminó el registro en la tabla {tabla} con el nodo {self.nombre_servicio}')
            se_elimino = True
        except Error as err:
            if print_msg:
                print(f'ERROR ::: Al eliminar el registro de la tabla {tabla} -> {err}')
        finally:
            cursor.close()
            return se_elimino

    def __str__(self):
        return f'Node({self.nombre_servicio}, {self.host}:{self.port}, {self.tipo_nodo}, {"Enabled" if self.enable else "Disabled"})'
