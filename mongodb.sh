#!/bin/bash

source ./common.sh

check_root_user

cp $SCRIPT_DIR/shell-roboshop-common/mongodb.repo /etc/yum.repos.d/mongodb.repo &>>$LOGS_FILE
VALIDATE $? "Adding MongoDB repo"

dnf install mongodb-org -y &>>$LOGS_FILE
VALIDATE $? "Installing MongoDB"

systemctl enable mongod &>>$LOGS_FILE
VALIDATE $? "Enabling MongoDB service"

systemctl start mongod &>>$LOGS_FILE
VALIDATE $? "Starting MongoDB service"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf &>>$LOGS_FILE
VALIDATE $? "Updating MongoDB bind address"

systemctl restart mongod &>>$LOGS_FILE
VALIDATE $? "Restarting MongoDB service"

print_execution_time