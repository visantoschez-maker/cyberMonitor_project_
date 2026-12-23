# Cyber Monitor
## Esquema de carpetas y su uso

````
cyberMonitor_project/
│
├── app/
│   │
│   ├── php/
│   │   ├── public/
│   │   │   ├── index.php
│   │   │   ├── login.php
│   │   │   ├── logout.php
│   │   │   └── dashboard.php
│   │   │
│   │   ├── config/
│   │   │   └── database.php
│   │   │
│   │   ├── includes/
│   │   │   ├── header.php
│   │   │   ├── sidebar.php
│   │   │   └── footer.php
│   │   │
│   │   └── assets/
│   │       ├── css/
│   │       │   └── style.css
│   │       ├── js/
│   │       │   └── dashboard.js
│   │       └── img/
│   │
│   └── python/
│       ├── main.py
│       ├── log_analyzer.py
│       ├── event_collector.py
│       ├── alert_manager.py
│       └── requirements.txt
│
├── database/
│   └── 01_tables.sql
│   └── 02_views.sql
│
├── docker/
│   ├── php/
│   │   └── Dockerfile
│   └── python/
│       └── Dockerfile
│
├── logs/
│   └── sample.log
│
├── reports/
│
├── docs/
│   ├── instalacion.md
│   ├── arquitectura.md
│   └── funcionalidades.md
│
├── docker-compose.yml
├── .env.example
├── .gitignore
└── README.md

````
La estructura del proyecto se organiza en distintas carpetas y archivos según su función. El directorio app/php contiene la aplicación web, mientras que app/python se encarga del análisis de seguridad.

Por su parte, database almacena la base de datos y las tablas, y docker reúne la configuración de contenedores necesaria para ejecutar el entorno.

En cuanto al seguimiento y los resultados, logs guarda los registros que se analizarán y reports reúne los informes generados. Finalmente, docs incluye la documentación del proyecto y README.md ofrece su presentación general.

## Desarrollo del proyecto
El desarrollo se dividirá en ocho fases ordenadas para evitar tener que rehacer configuraciones más adelante. 

En la Fase 1 se preparará el entorno de desarrollo instalando Visual Studio Code, PHP 8.3 o superior, Python 3, Docker Desktop, Git y una cuenta de GitHub, comprobando su funcionamiento mediante los comandos de versión correspondientes.

En la Fase 2 se creará la carpeta principal CyberMonitor junto con su estructura de directorios y archivos base (docker-compose.yml, .env.example, .gitignore y README.md), lo que puede hacerse desde una terminal Linux con comandos mkdir -p y touch. 

A continuación, en la Fase 3, se configurará la base de datos en MariaDB o MySQL con cuatro tablas iniciales (users, security_events, alerts y system_status), donde cada evento podrá recoger datos como su ID, tipo, descripción, fecha y hora, y nivel de importancia.

La Fase 4 se centrará en el motor en Python para analizar los registros, repartiendo las tareas entre main.py como punto de entrada, event_collector.py para recopilar registros, log_analyzer.py para analizar eventos y alert_manager.py para gestionar alertas, en un flujo secuencial que va desde el registro del sistema hasta la base de datos. Al principio se emplearán registros de prueba y luego registros reales de Linux con los permisos de lectura adecuados.

Después, en la Fase 5, se desarrollará el panel web en PHP con páginas principales como login.php, dashboard.php, index.php y logout.php. El panel principal mostrará el número de eventos registrados, el número de alertas, los eventos recientes, la distribución por categoría y el historial de actividad.

En la Fase 6 se configurará Docker con tres servicios independientes mediante docker-compose.yml: cybermonitor-php para el servidor web PHP, cybermonitor-python para el motor de análisis y cybermonitor-db para la base de datos, permitiendo iniciarlos con docker compose up -d --build y detenerlos con docker compose down. 

Más adelante, en la Fase 7, se reforzarán las medidas de seguridad con contraseñas en hash seguro, consultas SQL preparadas, protección frente a XSS y CSRF, validación de datos, control de sesiones, variables sensibles en .env, permisos mínimos en los contenedores y revisión de puertos expuestos.

Por último, en la Fase 8 se publicará el proyecto en GitHub reuniendo el código fuente, la documentación de instalación, la arquitectura, las capturas del dashboard, las instrucciones de despliegue en Docker y ejemplos de registros analizados. El proceso arrancará con git init, git add . y git commit -m "Initial CyberMonitor structure", para después enlazar el repositorio remoto y subir el proyecto.

## Base de Datos

Crearemos la base de datos siguiendo el esquema ER de a continuacion:

````mermaid

erDiagram

    USERS {
        int id_user PK
        varchar username UK
        varchar email UK
        varchar password_hash
        enum role
        boolean is_active
        datetime last_login
    }

    MONITORED_HOSTS {
        int id_host PK
        varchar name_server
        varchar ip_address
        enum operating_system
        enum status_server
        datetime last_seen
    }

    SECURITY_EVENTS {
        int id_event PK
        int id_host FK
        varchar name_event
        enum type_event
        text description
        varchar source
        varchar source_ip
        varchar username
        datetime date_event
        enum priority_event
    }

    ALERTS {
        int id_alert PK
        int id_event FK
        int id_host FK
        int id_user FK
        varchar name_alert
        text description
        enum level_alert
        enum status_alert
        datetime date_alert
        datetime date_resolved
    }

    SYSTEM_METRICS {
        int id_metric PK
        int id_host FK
        decimal cpu_usage
        decimal ram_total_gb
        decimal ram_used_gb
        decimal ram_available_gb
        decimal disk_total_gb
        decimal disk_used_gb
        decimal disk_free_gb
        decimal disk_usage_percent
        bigint uptime_seconds
        datetime collected_at
    }

    PROCESS_SNAPSHOTS {
        int id_process PK
        int id_metric FK
        varchar process_name
        bigint process_id
        decimal cpu_percent
        decimal memory_mb
        datetime collected_at
    }

    DISK_METRICS {
        int id_disk PK
        int id_metric FK
        varchar mount_point
        varchar filesystem
        decimal total_gb
        decimal used_gb
        decimal free_gb
        decimal usage_percent
    }

    AUDIT_LOGS {
        int id_audit PK
        int id_host FK
        int id_user FK
        varchar action
        text details
        enum result
        datetime executed_at
    }

    USERS ||--o{ ALERTS : "gestiona"
    USERS ||--o{ AUDIT_LOGS : "realiza"

    MONITORED_HOSTS ||--o{ SECURITY_EVENTS : "genera"
    MONITORED_HOSTS ||--o{ ALERTS : "presenta"
    MONITORED_HOSTS ||--o{ SYSTEM_METRICS : "registra"
    MONITORED_HOSTS o|--o{ AUDIT_LOGS : "registra"

    SECURITY_EVENTS o|--o{ ALERTS : "origina"

    SYSTEM_METRICS ||--o{ PROCESS_SNAPSHOTS : "contiene"
    SYSTEM_METRICS ||--o{ DISK_METRICS : "contiene"
````

Crearemos vistas para trabajar sobre la base de datos en 02_views.sql.
