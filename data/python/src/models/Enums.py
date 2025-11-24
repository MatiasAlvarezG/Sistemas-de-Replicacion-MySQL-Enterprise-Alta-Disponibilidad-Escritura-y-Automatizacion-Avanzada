from enum import Enum, auto

class NodeType(Enum):
    MASTER = auto()
    SLAVE = auto()
    NORMAL = auto()

class TopologyType(Enum):
    MASTER_SLAVE = 'ME'
    MASTER_MASTER = 'MM'
    CIRCULAR = 'C'
    GROUP_SINGLE_PRIMARY = 'GRS'
    GROUP_MULTI_PRIMARY = 'GRM'

class DataSyncType(Enum):
    ASYNC = 'async'
    SEMI_SYNC = 'semi-sync'
    SYNC = 'sync'

if __name__=='__main__':
    pass
