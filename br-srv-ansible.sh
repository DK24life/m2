set -e
apt-get update && apt-get install -y ansible sshpass

cat << 'EOF' > /etc/ansible/hosts
HQ-SRV ansible_host=10.10.100.2 ansible_user=sshuser ansible_password=P@ssw0rd ansible_port=2026
HQ-CLI ansible_host=10.10.200.2 ansible_user=user ansible_password=resu
HQ-RTR ansible_host=10.10.10.1 ansible_user=net_admin ansible_password=P@ssw0rd ansible_connection=network_cli ansible_network_os=ios
BR-RTR ansible_host=10.10.10.2 ansible_user=net_admin ansible_password=P@ssw0rd ansible_connection=network_cli ansible_network_os=ios

[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

cat << 'EOF' > /etc/ansible/ansible.cfg
[defaults]
inventory = /etc/ansible/hosts
host_key_checking = False
EOF

ansible -m ping all

sed -i 's|^pool pool\.ntp\.org iburst$|#pool pool.ntp.org iburst\nserver 172.16.1.1 iburst|' /etc/chrony.conf

systemctl restart chronyd
sleep 3
chronyc sources
