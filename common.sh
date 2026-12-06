#!/bin/bash

USERID="$(id -u)"
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
SCRIPT_DIR="$PWD"
START_TIME=$(date +%s)
MONGODB_HOST="mongodb.daws-hemalatha.online"
MYSQL_HOST="mysql.daws-hemalatha.online"

mkdir -p "$LOGS_FOLDER"

echo "$(date +'%Y-%m-%d %H:%M:%S') | Script started executing at: $(date)" | tee -a "$LOGS_FILE"

check_root_user() {
    if [ "$USERID" -ne 0 ]; then
        echo -e "$R This script should be run as root user $N" | tee -a "$LOGS_FILE"
        exit 1
    fi
}

VALIDATE() {
    if [ "$1" -ne 0 ]; then
        echo -e "$2.........$R FAILURE $N" | tee -a "$LOGS_FILE"
        exit 1
    else
        echo -e "$2.........$G SUCCESS $N" | tee -a "$LOGS_FILE"
    fi
}

nodejs_setup() {
    dnf list installed nodejs &>>"$LOGS_FILE"
    if [ $? -eq 0 ]; then
        echo -e "$Y NodeJS is already installed.....SKIPPING $N" | tee -a "$LOGS_FILE"
    else 
        dnf module list nodejs &>>"$LOGS_FILE"
        VALIDATE $? "Checking NodeJS module"

        dnf module disable nodejs -y &>>"$LOGS_FILE"
        VALIDATE $? "Disabling NodeJS module"

        dnf module enable nodejs:20 -y &>>"$LOGS_FILE"
        VALIDATE $? "Enabling NodeJS 20 version module"

        dnf install nodejs -y &>>"$LOGS_FILE"
        VALIDATE $? "Installing NodeJS"

        npm install &>>"$LOGS_FILE"
        VALIDATE $? "Installing NodeJS dependencies"
    fi
}

java_setup() {
    dnf install maven -y &>>"$LOGS_FILE"
    VALIDATE $? "Installing Maven"

    cd /app
    mvn clean package &>>"$LOGS_FILE"
    VALIDATE $? "Building the Java application"

    mv target/$app_name-1.0.jar $app_name.jar
    VALIDATE $? "Renaming the $app_name JAR file"
}

python_setup() {
    dnf install python3 gcc python3-devel -y &>>"$LOGS_FILE"
    VALIDATE $? "Installing Python 3.6"

    cd /app
    pip3 install -r requirements.txt &>>"$LOGS_FILE"
    VALIDATE $? "Installing Python dependencies"
}

app_setup() {
     # creating system user
    id roboshop &>>"$LOGS_FILE"
    if [ $? -ne 0 ]; then
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
        VALIDATE $? "Adding roboshop user"
    else
        echo -e "$Y roboshop user already exists.....SKIPPING $N" | tee -a "$LOGS_FILE"
    fi 
    
     # downloading the app
    mkdir -p /app
    VALIDATE $? "Creating /app directory"

    curl -L -o /tmp/$app_name.zip https://roboshop-artifacts.s3.amazonaws.com/$app_name.zip
    VALIDATE $? "Downloading $app_name code"

    cd /app
    VALIDATE $? "Changing directory to /app"

    rm -rf /app/* &>>"$LOGS_FILE"
    VALIDATE $? "Cleaning /app directory"

    unzip -o /tmp/$app_name.zip &>>"$LOGS_FILE"
    VALIDATE $? "Extracting $app_name code"
}

systemd_setup() {

    cp $SCRIPT_DIR/shell-roboshop-common/$app_name.service /etc/systemd/system/$app_name.service &>>"$LOGS_FILE"
    VALIDATE $? "Copying $app_name systemd service file"

    systemctl daemon-reload &>>"$LOGS_FILE"
    VALIDATE $? "Reloading systemd"

    systemctl enable $app_name &>>"$LOGS_FILE"
    VALIDATE $? "Enabling $app_name service"

    systemctl restart $app_name &>>"$LOGS_FILE"
    VALIDATE $? "Starting $app_name service"
}

app_restart() {
    systemctl restart $app_name &>>"$LOGS_FILE"
    VALIDATE $? "Restarting $app_name service"
}

print_execution_time() {
    END_TIME=$(date +%s)
    EXECUTION_TIME=$((END_TIME - START_TIME))
    echo "$(date +'%Y-%m-%d %H:%M:%S') Script finished executing at: $(date)" | tee -a "$LOGS_FILE"
    echo "Total script execution time: $EXECUTION_TIME seconds" | tee -a "$LOGS_FILE"
}
