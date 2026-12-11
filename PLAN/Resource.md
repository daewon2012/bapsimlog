
# Develop Environment
Name : dev
사용 : True
OS : windows
address : 127.0.0.1
docker : 29.8.1
docker compose : 5.5.1

# Test Environment
Name : Test
사용 : True
address : 192.168.100.154
ssh : 
  - port : 22
  - id : daewon2012
OS : Ubuntu 24.04
docker : 29.4.2
docker compose : 1.29.2
network : 내부망

# Stage Environment
Name : Stage
사용 : True
address : 192.168.100.157
ssh :
  - port : 22
  - id : daewon2012
OS : Ubuntu 24.04
docker : 29.4.2
docker compose : 1.29.2
network : 내부망

# Production Environment
Name : Pub
사용 : True
address : 
port : 
id : 
os : 
docker : 
docker compose : 
network :
ssh :
