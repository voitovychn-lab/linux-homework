# Фінальний проєкт — DevOps

**Войтович Назар**

## Мета проєкту

Автоматизація створення хмарної інфраструктури AWS,
розгортання Django-застосунку в Kubernetes,
налаштування CI/CD, моніторингу та автоматичного
масштабування.

Регіон AWS: us-west-2.

## Використані технології

- AWS
- Terraform
- Amazon VPC
- Amazon EKS
- Amazon ECR
- Amazon RDS
- Amazon S3
- DynamoDB
- Docker
- Kubernetes
- Helm
- Jenkins
- Argo CD
- Prometheus
- Grafana
- GitHub

## Структура проєкту

```text
.
├── main.tf
├── backend.tf
├── outputs.tf
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   ├── eks/
│   ├── rds/
│   ├── jenkins/
│   ├── argo_cd/
│   └── monitoring/
├── charts/
│   └── django-app/
├── docker/
│   └── django/
├── Jenkinsfile
├── docker-compose.yaml
├── .gitignore
└── README.md
```

## Архітектура проєкту

```mermaid
flowchart TD
    GitHub --> Jenkins
    Jenkins --> ECR
    Jenkins --> GitHub
    GitHub --> ArgoCD
    ArgoCD --> EKS
    ECR --> EKS
    EKS --> Django
    Django --> RDS
    EKS --> Prometheus
    Prometheus --> Grafana
    MetricsServer --> HPA
    HPA --> Django
    Terraform --> AWS
```

Terraform використовується для створення та керування
інфраструктурою AWS. Jenkins забезпечує збірку
Docker-образів, Argo CD відповідає за розгортання
застосунку, а Prometheus і Grafana — за моніторинг.

## Terraform-модулі

### S3 Backend

Модуль налаштовує S3-бакет для збереження Terraform
state та таблицю DynamoDB для блокування стану.

Для фінального проєкту використовується окремий ключ:

`final-project/terraform.tfstate`

### VPC

Модуль створює:

- VPC з CIDR 10.0.0.0/16.
- Дві публічні підмережі.
- Дві приватні підмережі.
- Internet Gateway.
- NAT Gateway.
- Таблиці маршрутизації.

Інфраструктура розміщується у двох Availability Zones.

### ECR

Створює репозиторій Docker-образів Django.

Назва репозиторію: `lesson-7-ecr`.

Передбачено сканування Docker-образів.

### EKS

Створює Kubernetes-кластер та групу робочих вузлів.

Основні налаштування:

- Назва кластера: lesson-7-eks.
- Тип EC2: t3.medium.
- Початкова кількість вузлів: 2.
- Мінімальна кількість вузлів: 2.
- Максимальна кількість вузлів: 3.
- IAM-ролі.
- OIDC-провайдер.
- EBS CSI Driver.
- Metrics Server.

EBS CSI Driver використовується для постійного
сховища Kubernetes, а Metrics Server забезпечує
отримання метрик для HPA.

### RDS

Модуль підтримує створення Amazon RDS або Aurora.

У фінальному проєкті налаштовано:

- PostgreSQL 17.2.
- Клас інстансу db.t3.medium.
- Обсяг сховища 20 GiB.
- Назва бази даних myapp.
- Користувач dbadmin.
- Приватні підмережі.
- Шифрування сховища.
- Резервне копіювання протягом 7 днів.
- Керування паролем через AWS Secrets Manager.

Публічний доступ до бази даних вимкнено.

Security Group дозволяє підключення з приватних
підмереж VPC через порт PostgreSQL 5432.

### Jenkins

Jenkins встановлюється через Helm.

Налаштування:

- Namespace: jenkins.
- Helm-чарт версії 5.8.27.
- Service типу ClusterIP.
- Порт 8080.
- Постійне сховище 10 GiB.
- Kubernetes Plugin.
- Git Plugin.
- Pipeline Plugin.
- Credentials Binding Plugin.

Jenkins використовується для автоматизації CI/CD.

### Argo CD

Argo CD встановлюється через Helm у namespace argocd.

Налаштовано Application django-app, який відстежує
Helm-чарт у гілці final-project.

Передбачено:

- Автоматичну синхронізацію.
- Prune.
- SelfHeal.
- GitOps-підхід до розгортання застосунку.

### Monitoring

Модуль monitoring встановлює Prometheus та Grafana
через Helm у namespace monitoring.

Prometheus збирає метрики Kubernetes.

Grafana використовується для візуалізації метрик.

Джерело даних Grafana:

http://prometheus-server.monitoring.svc:80

## Безпека інфраструктури

Для забезпечення безпеки передбачено:

- Розділення публічних та приватних підмереж.
- IAM-ролі та політики доступу.
- Security Groups.
- Обмеження доступу до RDS.
- Шифрування сховища RDS.
- AWS Secrets Manager для пароля бази даних.
- Kubernetes Secret для підключення Django до RDS.
- Jenkins Credentials для доступу до GitHub.
- Виключення Terraform state та конфіденційних
  файлів із Git через .gitignore.

## Helm-чарт Django

Helm-чарт знаходиться в charts/django-app.

Містить:

- Deployment.
- Service.
- ConfigMap.
- Horizontal Pod Autoscaler.
- values.yaml.

Застосунок використовує Docker-образ з Amazon ECR
та підключається до Amazon RDS.

Пароль бази даних передається через окремий
Kubernetes Secret.

Service типу LoadBalancer забезпечує доступ
до Django-застосунку.

## Автоматичне масштабування

Для Django налаштовано Horizontal Pod Autoscaler.

Параметри:

- Мінімальна кількість подів: 2.
- Максимальна кількість подів: 6.
- Цільове завантаження CPU: 70%.
- CPU requests: 100m.
- CPU limits: 500m.
- Memory requests: 128Mi.
- Memory limits: 512Mi.

Metrics Server забезпечує отримання метрик CPU
для автоматичного масштабування.

## CI/CD Pipeline

Jenkinsfile описує три основні етапи:

### Checkout

Отримання вихідного коду з GitHub.

### Build and Push Docker Image

Kaniko збирає Docker-образ Django та публікує
його в Amazon ECR.

Тег образу формується на основі BUILD_NUMBER.

### Update Helm Values

Jenkins оновлює image.tag у файлі
charts/django-app/values.yaml та надсилає
зміни до гілки final-project.

Argo CD відстежує зміни та автоматично
синхронізує Kubernetes-ресурси.

## Підготовка середовища

Необхідні інструменти:

- Terraform.
- AWS CLI.
- Docker.
- kubectl.
- Helm.
- Git.
- AWS-акаунт.
- GitHub-репозиторій.

Перед розгортанням необхідно налаштувати AWS
Credentials та створити S3 Backend за допомогою
модуля s3-backend.

## Розгортання інфраструктури

Команди виконуються з кореневої папки проєкту.

```bash
terraform init
terraform fmt -check -recursive
terraform validate
```

Перегляд запланованих змін:

```bash
terraform plan
```

Під час першого розгортання необхідно спочатку
створити AWS-інфраструктуру та встановити Argo CD,
оскільки ресурс Application потребує наявності
відповідного CRD у Kubernetes.

```bash
terraform apply -target=module.vpc -target=module.ecr -target=module.eks -target=module.rds
```

Налаштування доступу до EKS:

```bash
aws eks update-kubeconfig --region us-west-2 --name lesson-7-eks
```

Встановлення Argo CD:

```bash
terraform apply -target=module.argo_cd.helm_release.argocd
```

Створення решти ресурсів:

```bash
terraform apply
```

## Налаштування RDS

Отримати адресу бази даних:

```bash
terraform output -raw db_endpoint
```

Отриману адресу необхідно вказати у параметрі
config.POSTGRES_HOST файлу charts/django-app/values.yaml.

Пароль бази даних необхідно отримати з AWS
Secrets Manager.

Створити Kubernetes Secret:

```bash
kubectl create secret generic django-app-db-secret --from-literal=POSTGRES_PASSWORD="<RDS_PASSWORD>" -n default
```

Зміни адреси RDS необхідно зберегти в GitHub.
Пароль до GitHub не завантажується.

## Перевірка Kubernetes

```bash
kubectl get nodes
kubectl get all -n jenkins
kubectl get all -n argocd
kubectl get all -n monitoring
kubectl get all -n default
kubectl get hpa
kubectl top pods
kubectl top nodes
```

## Налаштування та перевірка Jenkins

```bash
kubectl port-forward svc/jenkins 8080:8080 -n jenkins
```

Адреса: http://localhost:8080

У Jenkins необхідно створити Credentials типу
Username with password з ідентифікатором
github-gitops.

Створити Pipeline Job із Jenkinsfile,
вказати GitHub-репозиторій та гілку final-project.

Запустити Build Now та перевірити:

- Checkout.
- Build and Push Docker Image.
- Update Helm Values.
- Публікацію образу в ECR.
- Оновлення image.tag у GitHub.

## Перевірка Argo CD

```bash
kubectl port-forward svc/argocd-server 8081:443 -n argocd
```

Адреса: http://localhost:8081

Для Application django-app необхідно перевірити:

- Статус Synced.
- Статус Healthy.
- Автоматичне оновлення Docker-образу.
- Стан Kubernetes-ресурсів.

## Перевірка Prometheus

```bash
kubectl port-forward svc/prometheus-server 9090:80 -n monitoring
```

Адреса: http://localhost:9090

Приклади PromQL-запитів:

```promql
up
```

```promql
sum(rate(container_cpu_usage_seconds_total[5m])) by (pod)
```

```promql
sum(container_memory_working_set_bytes) by (pod)
```

## Перевірка Grafana

```bash
kubectl port-forward svc/grafana 3000:80 -n monitoring
```

Адреса: http://localhost:3000

У Grafana необхідно перевірити підключення
Prometheus та імпортувати Kubernetes Dashboard.

Основні показники моніторингу:

- Використання CPU.
- Використання RAM.
- Стан подів.
- Стан робочих вузлів.
- Доступність сервісів.

## Локальний запуск Django

Для локального запуску передбачено Docker Compose
із Django та PostgreSQL.

Перед запуском необхідно встановити змінну
середовища POSTGRES_PASSWORD.

```bash
docker compose up --build
```

Адреса застосунку: http://localhost:8000

Зупинка:

```bash
docker compose down
```

## Видалення AWS-ресурсів

Після завершення роботи необхідно видалити
створену інфраструктуру, щоб уникнути витрат.

```bash
terraform destroy
```

## GitHub

Репозиторій:

https://github.com/voitovychn-lab/linux-homework

Гілка фінального проєкту: final-project.

## Стан виконання

Підготовлено конфігурацію хмарної інфраструктури AWS
з використанням Terraform.

Налаштовано компоненти VPC, EKS, ECR, RDS, Jenkins,
Argo CD, Prometheus та Grafana.

Підготовлено CI/CD Pipeline, Helm-чарти та конфігурацію
автоматичного масштабування Django-застосунку.

Виконано форматування Terraform-коду та підготовлено
документацію для розгортання інфраструктури.

## Висновок

У межах фінального проєкту підготовлено
конфігурацію хмарної інфраструктури AWS
з використанням Terraform.

Передбачено автоматизацію CI/CD за допомогою
Jenkins та Argo CD, розгортання Django в Amazon
EKS, використання Amazon RDS та ECR.

Для моніторингу налаштовано Prometheus і Grafana,
а для автоматичного масштабування застосунку
передбачено Horizontal Pod Autoscaler.