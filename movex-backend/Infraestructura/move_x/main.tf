provider "aws" {
  region = var.region
}

module "vpc" {
  source = "./modules/vpc"
  region = var.region
}

module "ec2" {

  source = "./modules/ec2"
  subnet_public1 = module.vpc.subnet_public1
  subnet_public2 = module.vpc.subnet_public2
  subnet_private1 = module.vpc.subnet_private1
  subnet_private2 = module.vpc.subnet_private2
  subnet_private3 = module.vpc.subnet_private3
  subnet_private4 = module.vpc.subnet_private4
  vpc_name = module.vpc.vpc_name

}

module "rds" {
  source = "./modules/rds"
  region = var.region
  subnet_private3 = module.vpc.subnet_private3
  subnet_private4 = module.vpc.subnet_private4 
  instance_private_ip2 = module.ec2.instance_private_ip2
  vpc_name = module.vpc.vpc_name
}

