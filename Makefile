.PHONY: help up down shell logs restart add test lint format build clean \
        kafka-topics kafka-produce kafka-consume spark-submit airflow-dags

# ── Default 
help:
	@echo ""
	@echo "  Data Engineering Template — available commands"
	@echo ""
	@echo "  Stack"
	@echo "    make up               Start all services"
	@echo "    make down             Stop all services"
	@echo "    make build            Rebuild devcontainer image"
	@echo "    make clean            Stop + remove volumes"
	@echo ""
	@echo "  Dev"
	@echo "    make shell            Shell inside devcontainer"
	@echo "    make logs s=<service> Tail logs (e.g. make logs s=kafka)"
	@echo "    make restart s=<svc>  Restart a service"
	@echo "    make add p=<package>  Add a Python package"
	@echo ""
	@echo "  Code quality"
	@echo "    make test             Run pytest"
	@echo "    make lint             Ruff lint check"
	@echo "    make format           Ruff format + fix"
	@echo ""
	@echo "  Kafka"
	@echo "    make kafka-topics     List all Kafka topics"
	@echo "    make kafka-produce t=<topic>   Produce messages interactively"
	@echo "    make kafka-consume t=<topic>   Consume from beginning"
	@echo ""
	@echo "  Spark"
	@echo "    make spark-submit f=<file>     Submit a PySpark job"
	@echo ""
	@echo "  Airflow"
	@echo "    make airflow-dags     List all DAGs"
	@echo ""

# ── Stack 
up:
	docker compose up -d
	@echo ""
	@echo "  Services started:"
	@echo "    Airflow UI   → http://localhost:8080  (admin/admin)"
	@echo "    Spark UI     → http://localhost:8082"
	@echo "    Kafka UI     → http://localhost:8081"
	@echo "    Postgres     → localhost:5432"
	@echo ""

down:
	docker compose down

build:
	docker compose build devcontainer

clean:
	docker compose down -v --remove-orphans

# ── Dev 
shell:
	docker compose exec devcontainer bash

logs:
	docker compose logs -f $(s)

restart:
	docker compose restart $(s)

add:
	docker compose exec devcontainer uv add $(p)

# ── Code quality 
test:
	docker compose exec devcontainer uv run pytest

lint:
	docker compose exec devcontainer uv run ruff check src/ tests/ dags/

format:
	docker compose exec devcontainer uv run ruff format src/ tests/ dags/
	docker compose exec devcontainer uv run ruff check --fix src/ tests/ dags/

# ── Kafka helpers 
kafka-topics:
	docker compose exec kafka /opt/kafka/bin/kafka-topics.sh \
		--bootstrap-server localhost:9092 --list

kafka-produce:
	docker compose exec kafka /opt/kafka/bin/kafka-console-producer.sh \
		--bootstrap-server localhost:9092 --topic $(t)

kafka-consume:
	docker compose exec kafka /opt/kafka/bin/kafka-console-consumer.sh \
		--bootstrap-server localhost:9092 --topic $(t) --from-beginning

# ── Spark helpers 
spark-submit:
	docker compose exec devcontainer uv run spark-submit \
		--master spark://spark-master:7077 $(f)

# ── Airflow helpers 
airflow-dags:
	docker compose exec airflow-scheduler airflow dags list
