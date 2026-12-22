#!/bin/bash
# One-time host setup for the CSC418 final lab (Amazon Linux 2023, t3.small).
# Run as root (EC2 user data does this at first boot). Log: /var/log/csc418-setup.log
set -euxo pipefail
exec > >(tee -a /var/log/csc418-setup.log) 2>&1

# 1. 2 GB swap file (Lab 5.10) - Jenkins + app + Prometheus on 2 GB RAM
if [ ! -f /swapfile ]; then
  dd if=/dev/zero of=/swapfile bs=1M count=2048
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile swap swap defaults 0 0' >> /etc/fstab
fi

# 2. Java 17 (build), Java 21 (Jenkins controller), Maven, Git, Docker, pip
dnf install -y java-17-amazon-corretto-devel java-21-amazon-corretto-headless git docker python3-pip
dnf install -y maven-amazon-corretto17 || dnf install -y maven
J17=$(ls -d /usr/lib/jvm/java-17-amazon-corretto*/bin/java | head -1)
alternatives --set java "$J17" || true

# 3. Docker
systemctl enable --now docker
usermod -aG docker ec2-user

# 4. Jenkins LTS
curl -fsSL -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
dnf install -y jenkins
usermod -aG docker jenkins
J21=$(ls -d /usr/lib/jvm/java-21-amazon-corretto*/bin/java | head -1)
mkdir -p /etc/systemd/system/jenkins.service.d
# /tmp on AL2023 is a ~950 MiB tmpfs; Jenkins takes the node offline below 1 GiB,
# so give Jenkins its own temp dir on the EBS disk.
mkdir -p /var/lib/jenkins/tmp && chown jenkins:jenkins /var/lib/jenkins/tmp
cat > /etc/systemd/system/jenkins.service.d/override.conf <<CONF
[Service]
Environment="JENKINS_JAVA_CMD=$J21"
Environment="JAVA_OPTS=-Djava.awt.headless=true -Xmx512m -Djava.io.tmpdir=/var/lib/jenkins/tmp"
CONF
systemctl daemon-reload
systemctl enable --now jenkins

# 5. Ansible (Lab 5.9)
pip3 install ansible-core
ln -sf /usr/local/bin/ansible-playbook /usr/bin/ansible-playbook || true

# 6. Working copy of the repo for running the playbook
sudo -u ec2-user git clone https://github.com/ZainabNaeemm/csc418-final-197.git /home/ec2-user/csc418-final-197 || true

echo "CSC418 SETUP DONE"
