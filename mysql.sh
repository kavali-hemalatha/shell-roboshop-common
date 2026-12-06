#!/bin/bash

source ./common.sh
check_root_user

dnf install mysql-server -y &>>$LOGS_FILE
VALIDATE $? "Installing MySQL"

systemctl enable mysqld &>>$LOGS_FILE
VALIDATE $? "Enabling MySQL service"

systemctl start mysqld &>>$LOGS_FILE
VALIDATE $? "Starting MySQL service"

echo "setting up MySQL root password"
mysql_secure_installation --set-root-pass RoboShop@1
VALIDATE $? "Setting up MySQL root password"

print_execution_time