#!/bin/bash

source ./common.sh
check_root_user

dnf module disable nginx -y &>>$LOGS_FILE
VALIDATE $? "Disabling Nginx module"

dnf module enable nginx:1.24 -y &>>$LOGS_FILE
VALIDATE $? "Enabling Nginx 1.24 version module"

dnf install nginx -y &>>$LOGS_FILE
VALIDATE $? "Installing Nginx"

systemctl enable nginx &>>$LOGS_FILE
VALIDATE $? "Enabling Nginx service"

systemctl start nginx &>>$LOGS_FILE
VALIDATE $? "Starting Nginx service"

rm -rf /usr/share/nginx/html/* &>>$LOGS_FILE
VALIDATE $? "Clearing Nginx default content"

curl -o /tmp/frontend.zip https://roboshop-artifacts.s3.amazonaws.com/frontend-v3.zip
VALIDATE $? "Downloading frontend application"

unzip /tmp/frontend.zip -d /usr/share/nginx/html/ &>>$LOGS_FILE
VALIDATE $? "Extracting frontend application"

rm -rf /etc/nginx/nginx.conf &>>$LOGS_FILE
VALIDATE $? "Removing default Nginx configuration"

cp $SCRIPT_DIR/nginx.conf /etc/nginx/nginx.conf &>>$LOGS_FILE
VALIDATE $? "Copying Nginx configuration"

systemctl restart nginx &>>$LOGS_FILE
VALIDATE $? "Restarting Nginx service"