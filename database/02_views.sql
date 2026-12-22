---------------------------------
--//VISTAS\\--

--Vista que recopila los datos de la página principal--

CREATE OR REPLACE VIEW V_DASHBOARD_SUMMARY AS
SELECT
    (SELECT COUNT(*)
     FROM MONITORED_HOSTS) AS total_servers,
    (SELECT COUNT(*)
     FROM MONITORED_HOSTS
     WHERE status_server = 'online') AS online_servers,
    (SELECT COUNT(*)
     FROM SECURITY_EVENTS) AS total_events,
    (SELECT COUNT(*)
     FROM ALERTS
     WHERE status_alert = 'Open') AS open_alerts,
    (SELECT COUNT(*)
     FROM ALERTS
     WHERE level_alert = 'Critical'
     AND status_alert IN ('Open', 'Investigating'))
     AS critical_alerts;

--Vista que muestra los últimos eventos registrados junto con el servidor que los ha generado--
CREATE OR REPLACE VIEW V_RECENT_EVENTS AS
SELECT
    e.id_event,
    h.name_server,
    e.name_event,
    e.type_event,
    e.description,
    e.source,
    e.source_ip,
    e.username,
    e.priority_event,
    e.date_event
FROM SECURITY_EVENTS e INNER JOIN MONITORED_HOSTS h ON e.id_host = h.id_host;

--Vista la cual permite consultar las alertas que necesitan atención y el usuario que las tiene asignadas--
CREATE OR REPLACE VIEW V_OPEN_ALERTS AS
SELECT
    a.id_alert,
    h.name_server,
    a.name_alert,
    a.description,
    a.level_alert,
    a.status_alert,
    u.username AS assigned_user,
    a.date_alert
FROM ALERTS a INNER JOIN MONITORED_HOSTS h ON a.id_host = h.id_host
LEFT JOIN USERS u ON a.id_user = u.id_user
WHERE a.status_alert IN ('Open', 'Investigating');

--Vista que muestra la medición más reciente de cada servidor. Es una de las vistas más importantes para visualizar el rendimiento de los equipos.--
CREATE OR REPLACE VIEW V_LATEST_METRICS AS
SELECT
    h.id_host,
    h.name_server,
    h.status_server,
    m.cpu_usage,
    m.ram_total_gb,
    m.ram_used_gb,
    m.ram_available_gb,
    m.disk_total_gb,
    m.disk_used_gb,
    m.disk_free_gb,
    m.disk_usage_percent,
    m.uptime_seconds,
    m.collected_at
FROM MONITORED_HOSTS h LEFT JOIN SYSTEM_METRICS m ON m.id_metric = ( SELECT sm.id_metric FROM SYSTEM_METRICS sm
        WHERE sm.id_host = h.id_host
        ORDER BY sm.collected_at DESC,
                 sm.id_metric DESC
        LIMIT 1);

--Vista que agrupa los eventos por fecha, tipo y prioridad. Nos servirá para construir gráficas en PHP.--
CREATE OR REPLACE VIEW V_DAILY_EVENTS AS
SELECT DATE(date_event) AS event_date, type_event,priority_event, COUNT(*) AS total_events
FROM SECURITY_EVENTS
GROUP BY DATE(date_event), type_event, priority_event;

-- Vista la cual permite identificar los procesos que más CPU y memoria consumen--

CREATE OR REPLACE VIEW V_TOP_PROCESSES AS 
SELECT
    h.name_server,
    p.process_name,
    p.process_id,
    p.cpu_percent,
    p.memory_mb,
    p.collected_at
FROM PROCESS_SNAPSHOTS p 
INNER JOIN SYSTEM_METRICS m ON p.id_metric = m.id_metric
INNER JOIN MONITORED_HOSTS h ON m.id_host = h.id_host;
