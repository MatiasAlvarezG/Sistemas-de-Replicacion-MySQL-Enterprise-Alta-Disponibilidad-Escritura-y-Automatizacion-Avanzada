import re
from os.path import exists
from docker import from_env


def get_conf(FILE, PATRONES:list): 
    '''
    Método para obtener la configuración del archivo de configuración de proyecto (conf.dat).

    Parameters
    ---
    - FILE (str) : Ruta del archivo conf.dat.
    - PATRONES (list) : Patrones a buscar en el archivo FILE. Por ejemplo ["MAX_MASTER", "MAX_SLAVE"].

    Raises
    ---
    - TypeError : Falta pasar alguno de los parámetros.
    - FileNotFoundError : El archivo de configuración pasado por parámetro no existe.
	
    '''

    if not FILE or not isinstance(FILE, str):
        raise TypeError('ERROR ::: Se esperaba la ruta del archivo de configuración!')
    else:
        if not exists(FILE):
            raise FileNotFoundError('ERROR ::: El archivo de configuración pasado NO EXISTE!')

    if not PATRONES or not isinstance(PATRONES, list):
        raise TypeError('ERROR ::: Se esperaba una lista de patrones a buscar. Por ejemplo ["MAX_MASTER", "MAX_SLAVE"]')

    resultados = {}
    regex = r"(" + "|".join(PATRONES) + r")=(.*)"

    with open(FILE, 'r') as archivo:

        for linea in archivo:
            coincidencia = re.search(regex, linea)
            
            if coincidencia:
                parametro = coincidencia.group(1)  
                valor = coincidencia.group(2)      
                resultados[parametro] = valor

    return resultados


def obtener_ip_contenedor(nombre_contenedor:str) -> str:
    '''
    Obtiene la IP de un contenedor por su nombre.

    Parameters
    ---
    - nombre_contendor (str) : Nombre del contenedor en la definición de servicios de docker-compose.yml (es decir, la propiedad container_name) 

    ''' 

    cliente = from_env()
    try:
        contenedor = cliente.containers.get(nombre_contenedor)
        redes = contenedor.attrs['NetworkSettings']['Networks']
        for nombre_red, config_red in redes.items():
            return config_red['IPAddress']
    except Exception as e:
        print(f'ERROR ::: No se pudo obtener la IP del contenedor {nombre_contenedor} : {str(e)}')
        return None


if '__name__' == '__main__':
    pass
