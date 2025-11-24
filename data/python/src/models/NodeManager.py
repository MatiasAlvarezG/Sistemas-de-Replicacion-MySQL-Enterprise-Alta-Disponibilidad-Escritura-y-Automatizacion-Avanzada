from os.path import abspath, join, dirname
from sys import path
#from time import sleep
path.append(abspath(join(dirname(__file__), '../..')))

from models.Enums import DataSyncType, TopologyType, NodeType
from utils.utils import get_conf
from models.NodeMySQL import NodeMySQL
from random import randint

class NodeManager:
    '''
    Centraliza y coordina la gestión de múltiples nodos en un entorno de replicación. 
    Su utilidad radica en que encapsula la lógica de alto nivel para manejar la interacción con los nodos, 
    lo que simplifica el código, mejora la mantenibilidad y permite escalar el sistema de manera eficiente.
    '''
    _instance = None

    def __new__(cls, *args, **kwargs):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance


    def __init__(self, topologia: TopologyType, direccion: str = 'U', data_sync: dict = None):
        if not hasattr(self, 'initialized'):
            self._FILE = join(abspath(dirname(__file__)),'../../../mysql/conf/conf.dat')
            
            self.nodos = {NodeType.MASTER.name : [], NodeType.SLAVE.name : [], NodeType.NORMAL.name : []}
            self.topologia = topologia
            self.direccion = direccion # 'U' ó 'B'
            self.data_sync = data_sync or {'type': DataSyncType.ASYNC, 'timeout': get_conf(self._FILE, ['SET_TIMEOUT'], 10000), 
                                           'replica_count': get_conf(self._FILE, ['SET_REPLICA_COUNT'], 1)}
            self._total_nodos = 0
            self.initialized = True


    def __obtener_posicion__(self, nodo: NodeMySQL):
        '''Retorna la posición exacta de un nodo'''
        try:
            pos = self.nodos[nodo.tipo_nodo.name].index(nodo)
        except:
            pos = -1
        return pos


    def agregar_nodo(self, nodo: NodeMySQL, conectar=True, print_msg=True) -> bool:
        '''Agrega un nodo. Si el nodo ya existe no se agrega.'''

        if not isinstance(nodo, NodeMySQL):
            return False
        else:
            nombre_erroneo = nodo.nombre_servicio is None or (isinstance(nodo.nombre_servicio, str) and nodo.nombre_servicio == '')
            host_erroneo = nodo.host is None or (isinstance(nodo.host, str) and nodo.host == '')
            if nombre_erroneo or host_erroneo:
                return False

        tipo_nodo = nodo.tipo_nodo.name

        # El nodo ya existe
        if self.__obtener_posicion__(nodo) > -1:
            print(f'INFO ::: El nodo {nodo.nombre_servicio} ya fue agregado previamente')
            return False
        else: # El nodo no existe
            self.nodos[tipo_nodo].append(nodo)
            self._total_nodos += 1
            if conectar:
                nodo.conectar(print_msg=print_msg)
            return True


    def quitar_nodo(self, nodo: NodeMySQL) -> bool:
        '''Se elimina un nodo especificado.'''
        if not isinstance(nodo, NodeMySQL):
            return False
        
        tipo_nodo = nodo.tipo_nodo.name
        pos = self.__obtener_posicion__(nodo) 

        if pos == -1 : # El nodo no existe previamente
            print(f'INFO ::: No se puede eliminar el nodo ya que no fue almacenado previamente.')
            return False
        
        else: # El nodo existe y se elimina
            nodo.desconectar()
            self.nodos[tipo_nodo].pop(pos)
            self._total_nodos -= 1
            return True


    def eliminar_todos_los_nodos(self, desconectar=True, print_msg=False):
        if desconectar:
           self.desconectar_todos_los_nodos(print_msg)

        self.nodos = {NodeType.MASTER.name : [], NodeType.SLAVE.name : [], NodeType.NORMAL.name : []}
        self._total_nodos = 0


    def conectar_nodo(self, nodo:NodeMySQL, force=False, print_msg=False) -> bool:
        '''Establece la conexión de un nodo a la base de datos'''
        if not isinstance(nodo, NodeMySQL):
            return False
        return nodo.conectar(force=force, print_msg=print_msg)


    def desconectar_nodo(self, nodo:NodeMySQL, print_msg=False) -> bool:
        if not isinstance(nodo, NodeMySQL):
            return False
        return nodo.desconectar(print_msg)
        

    def conectar_todos_los_nodos(self, force=False, print_msg=False):
        '''Genera la conexión con la base de datos a todos los nodos.'''
        exito=True
        for nodo in self.obtener_todos_los_nodos(exclude_normal=False):
            if not self.conectar_nodo(nodo=nodo, force=force, print_msg=print_msg):
                exito=False
        return exito


    def desconectar_todos_los_nodos(self, print_msg=False):
        '''Desconecta todos los nodos.'''
        exito=True
        for nodo in self.obtener_todos_los_nodos(exclude_normal=False):
            if not self.desconectar_nodo(nodo, print_msg):
                exito=False
        return exito


    def reiniciar_nodo(self, nodo, print_msg=False):
        nodo.desconectar(print_msg=print_msg)
        nodo.conectar(print_msg=print_msg)


    def reiniciar_todos_los_nodos(self, print_msg=False):
        self.desconectar_todos_los_nodos(print_msg=print_msg)
        self.conectar_todos_los_nodos(print_msg=print_msg)


    def insertar_registro_nodo_maestro(self, maestro:NodeMySQL, tabla, data:dict, reiniciar_post_ins='all', print_msg=True):
        '''
        Inserta un registro en un nodo maestro pasado por parámetro. 
        En caso que maestro sea None se busca el primer maestro disponible.

        La variable data hace referencia a un diccionario que contiene como clave las columnas y como valor el valor de la misma.
        La variable reiniciar_post_ins permite reiniciar los nodos después de alguna inserción. 
        Los valores aceptados son : [None, 'all', 'master']. 'all' Reinicia todos los nodos. 'master' solo el master. None ningún nodo.
        '''
        if maestro is None:
            if self._total_nodos == 0:
                return False
            
            maestro = self.__obtener_nodo_activo__(opciones=self.obtener_maestros(), aleatorio=False)

            # Se vuelve a verificar por si no existe ningún nodo activo
            if maestro is None:
                print('ERROR ::: No se pudo conseguir ningún maestro ya que ninguno esta activado')
                return False

        if maestro.insertar(tabla=tabla, data=data, print_msg=print_msg):
            if reiniciar_post_ins == 'all':
                self.reiniciar_todos_los_nodos(print_msg=print_msg)
            elif reiniciar_post_ins == 'master' :
                self.reiniciar_nodo(nodo=maestro, print_msg=print_msg)
            return True

        return False
         

    def consulta_agg(self, nodo:NodeMySQL, query=None, 
                     clausura=None, tabla=None, 
                     condicion=None, agg:str='COUNT', print_msg=False) -> list:
        '''
        Se hace una consulta agregada a un nodo especifico. 
        En caso de no pasarse un query debe pasarse: clausura, tabla y condicion[OPTIONAL].

        Retorna una lista de tuplas.
        '''

        AGG_TYPES = ['AVG', 'BIT_AND', 'BIT_OR', 'BIT_XOR', 'COUNT', 'GROUP_CONCAT',
                    'JSON_ARRAYAGG', 'JSON_OBJECTAGG',  'MAX', 'MIN',
                    'STD', 'STDDEV', 'STDDEV_POP', 'STDDEV_SAMP', 'SUM',
                    'VAR_POP','VAR_SAMP', 'VARIANCE']
        
        if query is None:
            if tabla is None:
                print('ERROR ::: Debe pasar una tabla!')
                return False
            
            if clausura is None:
                clausura='*'
            
            if not isinstance(agg, str) or agg.upper() not in AGG_TYPES:
                print('ERROR ::: No paso una función de agregación válida!')
                return False
            
            agg = agg.upper()
            query=f'SELECT {agg}({clausura}) FROM {tabla}'

            if condicion:
                query=f'{query} WHERE {condicion}'

        return nodo.consultar(query=query, print_msg=print_msg)


    def __obtener_lista_por_tipo__(self, tipo:NodeType):
        return self.nodos[tipo] # [self.lista_nodos[pos] for pos in self.pos_nodes[tipo]]


    def obtener_maestros(self) -> list:
        return self.__obtener_lista_por_tipo__(NodeType.MASTER.name)
    
    
    def obtener_esclavos(self) -> list:
        return self.__obtener_lista_por_tipo__(NodeType.SLAVE.name)

  
    def obtener_todos_los_nodos(self, exclude_normal=True) -> list:
        '''Retorna una lista con todos los nodos. Se pueden excluir los nodos Normales (exclude_normal=True)'''
        return self.obtener_maestros() + self.obtener_esclavos() + self.nodos[NodeType.NORMAL.name] \
          if exclude_normal else self.obtener_maestros() + self.obtener_esclavos()

    
    def __obtener_nodo_activo__(self, opciones:list, aleatorio=True):
        '''
        Devuelve un nodo que tenga un estado activo. 
        El parámetro aleatorio verdadero permite devolver cualquier nodo en el rango [0;N] (N cant nodos).
        En caso contrario prueba linealmente hasta encontrar algún nodo.
        En caso de no encontrar ninguno retorna None.
        '''
        if opciones is None or not isinstance(opciones, list) or len(opciones)==0:
            return None

        # Cantidad de nodos
        N = len(opciones)

        # Posiciones de los nodos a probar (se usa un auxiliar ya que se eliminan las posiciones visitadas)
        aux_opc = opciones.copy()

        # Posición inicial de búsqueda
        pos = randint(0,N-1) if aleatorio else 0
        nodo : NodeMySQL = aux_opc.pop(pos)
        encontrado = True if nodo.enable else False

        while not encontrado:
            N = len(aux_opc)

            if N <= 0:
                return None
            
            # Si no es aleatorio que actue como una cola y saque el primer elemento
            pos = 0 if not aleatorio else randint(0,N-1)

            nodo = aux_opc.pop(pos)

            encontrado = nodo.enable

        return nodo if encontrado else None
    

    def obtener_nodo(self, tipo=NodeType, activo=True, aleatorio=True) -> NodeMySQL | None:
        '''
        Retorna un nodo del tipo solicitado.
        Se puede obtener uno aleatorio si se especifica con el parámetro aleatorio=True.
        Si se especifica el parámetro activo=True entonces se garantiza devolver un nodo activo.
        En caso que no exista algún nodo ó su condición de activo se retorna None.
        '''
        if tipo is None:
            raise TypeError('ERROR ::: Debe pasar el tipo de nodo a buscar!')

        try:
            tipo = tipo.name
        except: # Se pasó NodeType.name
            pass

        N = len(self.nodos[tipo])

        if N > 0:
            if activo:  # Es requerimiento que este activo
                return self.__obtener_nodo_activo__(opciones=self.nodos[tipo], aleatorio=aleatorio)
            else: # Cualquier nodo esta bien
                return self.nodos[tipo][0] if not aleatorio else self.nodos[randint(0,N-1)]
            

    def __str__(self):
        return f'NodeManager(Topology: {self.topologia}, Total_Nodos: {self._total_nodos} [MASTER: {len(self.obtener_maestros())} | SLAVE: {len(self.obtener_esclavos())} | NORMAL: {len(self.__obtener_lista_por_tipo__(NodeType.NORMAL.name))}]'
