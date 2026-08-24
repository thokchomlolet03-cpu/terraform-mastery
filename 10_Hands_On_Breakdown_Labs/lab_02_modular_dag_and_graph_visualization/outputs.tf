output "infrastructure_summary" {
  value = {
    vpc_id            = module.network.vpc_id
    subnets           = module.network.subnet_ids
    compute_instances = module.compute.instance_ids
    cluster_nickname  = random_pet.cluster_name.id
  }
  description = "Complete compiled infrastructure topology"
}
