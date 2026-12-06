#!/bin/bash

source ./common.sh

check_root_user


dnf module disable redis -y &>>$LOGS_FILE
VALIDATE $? "Disabling Redis module"

dnf module enable redis:7 -y &>>$LOGS_FILE
VALIDATE $? "Enabling Redis 7 version module"

dnf install redis -y &>>$LOGS_FILE
VALIDATE $? "Installing Redis"

sed -i -e 's/127.0.0.1/0.0.0.0/g' -e '/protected-mode/s/yes/no/' /etc/redis/redis.conf &>>$LOGS_FILE
VALIDATE $? "Updating Redis bind address and protected mode"

systemctl enable redis &>>$LOGS_FILE
VALIDATE $? "Enabling Redis service" 

systemctl restart redis &>>$LOGS_FILE
VALIDATE $? "Starting Redis service"

print_execution_time