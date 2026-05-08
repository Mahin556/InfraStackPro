resource "aws_launch_template" "backend_lt" {
  depends_on = [ aws_db_instance.rds_instance ]
  name_prefix   = "backend-lt-${var.project}"
  image_id      = data.aws_ami.ami.id
  instance_type = "t2.micro"
  key_name      = var.key_name
  vpc_security_group_ids = [aws_security_group.instance_sg.id]
 
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size = 8
      volume_type = "gp3"
      delete_on_termination = true
    }
  }
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

# Important rule:
# You CANNOT hardcode a subnet inside aws_launch_template
# Subnet is selected at launch time (ASG or EC2), not in the template
}

resource "aws_autoscaling_group" "asg" {
  depends_on = [ aws_db_instance.rds_instance ]
  name                      = "${var.project}-asg"
  max_size                  = 4
  min_size                  = 1
  desired_capacity          = 1
  vpc_zone_identifier       = local.private_subnet_ids
  health_check_type         = "ELB"
  target_group_arns         = [aws_lb_target_group.tg.arn]
  

  launch_template {
    id      = aws_launch_template.backend_lt.id
    version = "$Latest"
  }

  # Tag all EC2 instances from ASG
  tag {
    key                 = "Name"
    value               = "ASG-WebServer"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_policy" "cpu_target_tracking" {
  depends_on = [ aws_db_instance.rds_instance ]
  name                   = "cpu-target-tracking"
  autoscaling_group_name = aws_autoscaling_group.asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 50   # maintain ASG average CPU at ~50%
    disable_scale_in    = false    # IMPORTANT → allows scale-in
  }
}