##### Save this values as secrets #####
#### tg_api_key = ""
#### tg_network = ""


# Twingate Configuration
resource "twingate_remote_network" "aws_demo_network" {
  name = "twingate-aws-demo-network"
}

resource "twingate_connector" "aws_demo_connector" {
  remote_network_id = twingate_remote_network.aws_demo_network.id
}

resource "twingate_connector_tokens" "aws_connector_tokens" {
  connector_id = twingate_connector.aws_demo_connector.id
}

###### AWS Resources ######

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = var.vpc_name
  }
}

# Create Public Subnet for Twingate Connector
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "us-east-1b"


  tags = {
    Name = "Public Subnet"
  }
}

# Create Private Subnet for EC2 and RDS instances
resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1b"


  tags = {
    Name = "Private Subnet"
  }
}

# Create a new public subnet in a different AZ
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1a"

  tags = {
    Name = "Public Subnet 2"
  }
}

# Create a new private subnet in a different AZ
resource "aws_subnet" "private_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.3.0/24"
  availability_zone       = "us-east-1a"

  tags = {
    Name = "Private Subnet 2"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "My Internet Gateway"
  }
}

# Create a Route Table for the Public Subnet
resource "aws_route_table" "public_route" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "Public Route Table"
  }
}

# Route Table Association for Public Subnet
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_route.id
}

# Route Table Association for Public Subnet 2
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public_route.id
}

# EC2 Instance in the Private Subnet
resource "aws_instance" "private_ec2" {
  ami           = "ami-020cba7c55df1f615" # Ubuntu 22.04 LTS AMI
  instance_type = "t3.micro"
  key_name      = "test-key-SSH"
  availability_zone = "us-east-1a"

  subnet_id = aws_subnet.private_2.id

  tags = {
    Name = "${var.vpc_name}-Private-EC2"
  }
}

# Create RDS Instance in the Private Subnet
resource "aws_db_instance" "private_rds" {
  allocated_storage    = 20
  instance_class       = "db.t3.micro"
  engine               = "mysql"
  engine_version       = "8.0"
  username             = "admin"
  password             = "password123"
  db_subnet_group_name = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  multi_az             = false
  publicly_accessible  = false

  tags = {
    Name = "${var.vpc_name}-Private-RDS"
  }
}

# Create DB Subnet Group for RDS
resource "aws_db_subnet_group" "rds_subnet_group" {
  name        = "rds-subnet-group"
  subnet_ids  = [aws_subnet.private.id, aws_subnet.private_2.id]
  description = "RDS DB Subnet Group"

  tags = {
    Name = "RDS Subnet Group"
  }
}

# Security Group for RDS Instance
resource "aws_security_group" "rds_sg" {
  name        = "rds-sg"
  description = "Allow internal access to RDS from private subnet"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.private.cidr_block] # Allow only private subnet to access
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "RDS Security Group"
  }
}


# Twingate Connector in Public Subnet
resource "aws_instance" "twingate_connector" {
  ami                         = "ami-013e7c86186ab7f87" # Twingate Connector AMI
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  key_name                    = "test-key-SSH"
  availability_zone           = "us-east-1a"

  user_data = <<-EOT
    #!/bin/bash
    set -e
    mkdir -p /etc/twingate/
    {
      echo TWINGATE_URL="https://${var.tg_network}.twingate.com"
      echo TWINGATE_ACCESS_TOKEN="${twingate_connector_tokens.aws_connector_tokens.access_token}"
      echo TWINGATE_REFRESH_TOKEN="${twingate_connector_tokens.aws_connector_tokens.refresh_token}"
    } > /etc/twingate/connector.conf
    sudo systemctl enable --now twingate-connector
  EOT

  subnet_id = aws_subnet.public_2.id

  tags = {
    Name = "Twingate Connector"
  }
}

# Twingate Group Configuration
resource "twingate_group" "aws_demo" {
  name = "aws demo group"
  ###### Getting user IDs from Twingate API (Group) https://www.twingate.com/docs/getting-started-with-the-api
  user_ids = ["VXNlcjo1OTgwMTQ="]
}

# Twingate Security Policy
data "twingate_security_policy" "test-policy" {
  name = "Default Policy"
}

# Twingate Resource for EC2 Instance
resource "twingate_resource" "aws_demo" {
  name               = "aws demo network resource"
  address            = aws_instance.private_ec2.private_ip
  remote_network_id  = twingate_remote_network.aws_demo_network.id
  security_policy_id = data.twingate_security_policy.test-policy.id

  protocols = {
    allow_icmp = true
    tcp = {
      policy = "RESTRICTED"
      ports  = ["22"]
    }
    udp = {
      policy = "ALLOW_ALL"
    }
  }

  access_group {
    group_id           = twingate_group.aws_demo.id
    security_policy_id = data.twingate_security_policy.test-policy.id
  }

  tags = {
    Name = "${var.vpc_name}-demo-resource"
  }

  is_active = true

}

 # Twingate Resources for RDS Instance
 resource "twingate_resource" "aws_demo_rds" {
   name               = "aws demo rds resource"
   address            = aws_db_instance.private_rds.address
   remote_network_id  = twingate_remote_network.aws_demo_network.id
   security_policy_id = data.twingate_security_policy.test-policy.id

   protocols = {
     allow_icmp = true
     tcp = {
       policy = "RESTRICTED"
       ports  = ["3306"]
     }
     udp = {
       policy = "ALLOW_ALL"
     }
   }

  access_group {
    group_id           = twingate_group.aws_demo.id
    security_policy_id = data.twingate_security_policy.test-policy.id
  }

  tags = {
    Name = "${var.vpc_name}-demo-resource"
  }

  is_active = true
}
