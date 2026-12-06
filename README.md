# Multi-Site Automated Hospital Management System

## Subject
System Network Administration

## Project Objective
To develop an automated hospital management
platform using Kubernetes, Docker and Ansible.

## Technologies Used
- Ubuntu Linux
- Python Flask
- HTML and CSS
- PostgreSQL
- Docker
- Kubernetes
- K3s and K3d
- NGINX
- Ansible
- Git and GitHub

## Simulated Hospital Branches
- Lahore: 10.10.10.0/24
- Karachi: 10.20.20.0/24
- Islamabad: 10.30.30.0/24

## Features
- Hospital Management Dashboard
- Patient Registration
- Centralized Database
- Docker Containerization
- Kubernetes Application Replication
- Load Balancing
- Automatic Pod Recovery
- Persistent Storage
- Database Backup and Restoration
- Multi-Site Network Simulation
- Ansible Automated Deployment
- Automated Application Rebuild

## Deployment
Prerequisites: Docker, K3d and Ansible.

For a fresh cluster:
sudo bash scripts/deploy.sh

For an existing cluster:
sudo ansible-playbook -i ansible/inventory.ini ansible/deploy.yml

## Testing
sudo bash scripts/test-platform.sh

## Limitations
This project is a single-machine university lab.
Three hospital sites are simulated using Docker networks.
Application-level redundancy is implemented.
Full physical multi-site and database high availability
are not implemented.
Fresh infrastructure rebuild remains unverified.

## Conclusion
The project demonstrates network administration,
container orchestration, application recovery,
database persistence and infrastructure automation.
