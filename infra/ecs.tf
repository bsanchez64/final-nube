locals {
  contenedor = "web"
}

resource "aws_ecs_cluster" "principal" {
  name = "${var.proyecto}-cluster"
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/${var.proyecto}"
  retention_in_days = 7
}

# Rol que usa ECS para descargar la imagen de ECR y escribir logs
resource "aws_iam_role" "ejecucion_tareas" {
  name = "${var.proyecto}-ecs-ejecucion"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ejecucion_tareas" {
  role       = aws_iam_role.ejecucion_tareas.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Task Definition inicial. Arranca con una imagen httpd pública para que el ALB
# quede saludable desde el primer apply. El pipeline la reemplaza por la imagen
# construida desde GitHub (registra nuevas revisiones de esta misma familia).
resource "aws_ecs_task_definition" "app" {
  family                   = var.proyecto
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ejecucion_tareas.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([{
    name      = local.contenedor
    image     = "public.ecr.aws/docker/library/httpd:2.4-alpine"
    essential = true
    portMappings = [{
      containerPort = 80
      protocol      = "tcp"
    }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.app.name
        awslogs-region        = var.region
        awslogs-stream-prefix = "web"
      }
    }
  }])
}

resource "aws_ecs_service" "app" {
  name             = "${var.proyecto}-servicio"
  cluster          = aws_ecs_cluster.principal.id
  task_definition  = aws_ecs_task_definition.app.arn
  desired_count    = var.tareas_deseadas
  launch_type      = "FARGATE"
  platform_version = "LATEST"

  # Rolling update: nunca baja de 2 tareas sanas, puede subir hasta el doble
  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
  health_check_grace_period_seconds  = 30

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets          = aws_subnet.publica[*].id
    security_groups  = [aws_security_group.tareas.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = local.contenedor
    container_port   = 80
  }

  # El pipeline cambia la task definition y el auto scaling cambia la cantidad:
  # Terraform no debe revertir esos cambios.
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  depends_on = [aws_lb_listener.http, aws_lb_listener.https]
}
