#!/bin/sh
# Al arrancar el contenedor, lee los metadatos de la tarea ECS (endpoint v4)
# y escribe el ID de la tarea y la zona de disponibilidad en el index.html.

TASK_ID="sin-ecs"
AZ="desconocida"

if [ -n "$ECS_CONTAINER_METADATA_URI_V4" ]; then
  META=$(wget -qO- "$ECS_CONTAINER_METADATA_URI_V4/task" 2>/dev/null)

  ARN=$(echo "$META" | grep -o '"TaskARN":"[^"]*"' | head -1 | cut -d'"' -f4)
  [ -n "$ARN" ] && TASK_ID="${ARN##*/}"

  ZONA=$(echo "$META" | grep -o '"AvailabilityZone":"[^"]*"' | head -1 | cut -d'"' -f4)
  [ -n "$ZONA" ] && AZ="$ZONA"
fi

echo "Tarea: $TASK_ID - Zona: $AZ"
sed -i "s|__TASK_ID__|$TASK_ID|g; s|__AZ__|$AZ|g" /usr/local/apache2/htdocs/index.html

exec httpd-foreground
