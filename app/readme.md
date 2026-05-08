```bash
python app.py

curl http://myproject-alb-1919214819.ap-south-1.elb.amazonaws.com/


curl http://13.233.144.41:5000/health

curl -X POST http://13.126.127.199:5000/users \
-H "Content-Type: application/json" \
-d '{"name":"Gaurav","email":"gaurav@test.com"}'

curl http://13.126.127.199:5000/users
```
```bash
CREATE DATABASE testdb;
USE testdb;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL
);
```
```bash
aws ssm get-parameter --name /rds/app/endpoint
aws ssm get-parameter --name /rds/app/port
aws secretsmanager get-secret-value --secret-id <secret-arn>
```