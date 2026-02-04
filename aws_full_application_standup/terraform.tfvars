 desired_capacity = 2
 min_capacity = 1
 max_capacity = 2
 alb_sg_ingress_rule = [
    {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = [ "0.0.0.0/0" ]
  },{
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = [ "0.0.0.0/0" ]
  },{
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["115.97.8.25/32"]
  }
 ]
 asg_sg_ingresss_rule = [{
    from_port = 80
    to_port = 80
    protocol = "tcp"
  }]
  