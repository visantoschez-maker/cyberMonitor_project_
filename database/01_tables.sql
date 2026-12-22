CREATE DATABASE cyberMonitor_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE cyberMonitor_db;

---------------------------------
--//TABLES\\--

--Usuarios de Cyber Monitor--
CREATE TABLE USERS (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin', 'analyst', 'viewer') NOT NULL DEFAULT 'viewer',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    date_created TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login DATETIME NULL
);

--Estado de los servidores--
CREATE TABLE MONITORED_HOSTS (
    id_host INT AUTO_INCREMENT PRIMARY KEY,
    name_server VARCHAR(100) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    operating_system ENUM('Linux', 'Windows', 'Other') NOT NULL DEFAULT 'Other',
    os_version VARCHAR(100) NULL,
    status_server ENUM('online', 'offline', 'unknown') NOT NULL DEFAULT 'unknown',
    last_seen DATETIME NULL,
    date_created TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (name_server, ip_address)
);

--Eventos Registrados--
CREATE TABLE SECURITY_EVENTS (
    id_event INT AUTO_INCREMENT PRIMARY KEY,
    id_host INT NOT NULL,
    name_event VARCHAR(100) NOT NULL,
    type_event ENUM('authentication', 'system', 'network', 'application', 'access', 'other') NOT NULL DEFAULT 'other',
    description TEXT NOT NULL,
    source VARCHAR(150) NULL,
    source_ip VARCHAR(45) NULL,
    username VARCHAR(100) NULL,
    date_event DATETIME NOT NULL,
    priority_event ENUM('Critical', 'High', 'Medium', 'Low', 'Info') NOT NULL DEFAULT 'Info', date_registered TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_event_host FOREIGN KEY (id_host) REFERENCES MONITORED_HOSTS(id_host) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_event_date (date_event),
    INDEX idx_event_priority (priority_event),
    INDEX idx_event_type (type_event)
)

--Alertas detectadas--
CREATE TABLE ALERTS (
    id_alert INT AUTO_INCREMENT PRIMARY KEY,
    id_event INT NULL,
    id_host INT NOT NULL,
    id_user INT NULL,
    name_alert VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    level_alert ENUM('Critical', 'High', 'Medium', 'Low') NOT NULL DEFAULT 'Medium',
    status_alert ENUM('Open', 'Investigating', 'Resolved', 'Dismissed') NOT NULL DEFAULT 'Open',
    date_alert TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_resolved DATETIME NULL,
    CONSTRAINT fk_alert_event FOREIGN KEY (id_event) REFERENCES SECURITY_EVENTS(id_event) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_alert_host FOREIGN KEY (id_host) REFERENCES MONITORED_HOSTS(id_host) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_alert_user FOREIGN KEY (id_user) REFERENCES USERS(id_user) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_alert_level (level_alert),
    INDEX idx_alert_status (status_alert),
    INDEX idx_alert_date (date_alert)
);

-- MEDICIONES DEL SISTEMA --

CREATE TABLE SYSTEM_METRICS (
    id_metric INT AUTO_INCREMENT PRIMARY KEY,
    id_host INT NOT NULL,
    cpu_usage DECIMAL(5,2) NULL,
    ram_total_gb DECIMAL(10,2) NULL,
    ram_used_gb DECIMAL(10,2) NULL,
    ram_available_gb DECIMAL(10,2) NULL,
    disk_total_gb DECIMAL(12,2) NULL,
    disk_used_gb DECIMAL(12,2) NULL,
    disk_free_gb DECIMAL(12,2) NULL,
    disk_usage_percent DECIMAL(5,2) NULL,
    uptime_seconds BIGINT UNSIGNED NULL,
    collected_at DATETIME NOT NULL,

    CONSTRAINT fk_metrics_host FOREIGN KEY (id_host) REFERENCES MONITORED_HOSTS(id_host) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_cpu CHECK (cpu_usage IS NULL OR cpu_usage BETWEEN 0 AND 100),
    CONSTRAINT chk_disk_percent CHECK (disk_usage_percent IS NULL OR disk_usage_percent BETWEEN 0 AND 100),

    INDEX idx_metrics_host_date (id_host, collected_at)
);

-- PROCESOS DEL SISTEMA --

CREATE TABLE PROCESS_SNAPSHOTS (
    id_process INT AUTO_INCREMENT PRIMARY KEY,
    id_metric INT NOT NULL,
    process_name VARCHAR(150) NOT NULL,
    process_id BIGINT UNSIGNED NOT NULL,
    cpu_percent DECIMAL(5,2) NULL,
    memory_mb DECIMAL(12,2) NULL,
    collected_at DATETIME NOT NULL,

    CONSTRAINT fk_process_metric FOREIGN KEY (id_metric) REFERENCES SYSTEM_METRICS(id_metric) ON DELETE CASCADE ON UPDATE CASCADE,

    INDEX idx_process_metric (id_metric),
    INDEX idx_process_cpu (cpu_percent)
);

-- MEDICIONES INDIVIDUALES DE DISCOS --

CREATE TABLE DISK_METRICS (
    id_disk INT AUTO_INCREMENT PRIMARY KEY,
    id_metric INT NOT NULL,
    mount_point VARCHAR(150) NOT NULL,
    filesystem VARCHAR(50) NULL,
    total_gb DECIMAL(12,2) NOT NULL,
    used_gb DECIMAL(12,2) NOT NULL,
    free_gb DECIMAL(12,2) NOT NULL,
    usage_percent DECIMAL(5,2) NOT NULL,

    CONSTRAINT fk_disk_metric FOREIGN KEY (id_metric) REFERENCES SYSTEM_METRICS(id_metric) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_disk_usage CHECK (usage_percent BETWEEN 0 AND 100),

    INDEX idx_disk_metric (id_metric)
);

-- REGISTRO DE AUDITORIA --

CREATE TABLE AUDIT_LOGS (
    id_audit INT AUTO_INCREMENT PRIMARY KEY,
    id_host INT NULL,
    id_user INT NULL,
    accion VARCHAR(100) NOT NULL,
    detalles TEXT NULL,
    result ENUM('Success', 'Error', 'Warning') NOT NULL DEFAULT 'Success',
    executed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_audit_host FOREIGN KEY (id_host) REFERENCES MONITORED_HOSTS(id_host) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_audit_user FOREIGN KEY (id_user) REFERENCES USERS(id_user) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_audit_date (executed_at),
    INDEX idx_audit_result (result)
);
