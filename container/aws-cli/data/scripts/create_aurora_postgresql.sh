#!/usr/bin/env bash

set -eu

__DIR__="$(dirname "${0}")"
. "${__DIR__}/lib/log.sh"
. "${__DIR__}/lib/ec2.sh"
. "${__DIR__}/lib/rds.sh"

# -------------------------------------------------------------------------------
# VPC
# -------------------------------------------------------------------------------

TEST_VPC_NAME="test-vpc"
TEST_VPC_ID="$(ec2__create_vpc "${TEST_VPC_NAME}")"
log_info "VPC ${TEST_VPC_NAME} was created (VPC.VpcId: ${TEST_VPC_ID})"

TEST_SUBNET_001_NAME="test-subnet-001"
TEST_SUBNET_001_ID="$(
    ec2__create_subnet \
        "${TEST_SUBNET_001_NAME}" \
        "${TEST_VPC_ID}"
    )"
log_info "VPC subnet ${TEST_SUBNET_001_NAME} was created (Subnet.SubnetId: ${TEST_SUBNET_001_ID})"

TEST_SUBNET_002_NAME="test-subnet-002"
TEST_SUBNET_002_ID="$(
    ec2__create_subnet \
        "${TEST_SUBNET_002_NAME}" \
        "${TEST_VPC_ID}"
    )"
log_info "VPC subnet ${TEST_SUBNET_002_NAME} was created (Subnet.SubnetId: ${TEST_SUBNET_002_ID})"

TEST_SECURITY_GROUP_NAME="test-security-group"
TEST_SECURITY_GROUP_ID="$(
    ec2__create_security_group \
        "${TEST_SECURITY_GROUP_NAME}" \
        "${TEST_VPC_ID}" \
        "test security group"
    )"
log_info "VPC security group ${TEST_SECURITY_GROUP_NAME} was created (GroupId: ${TEST_SECURITY_GROUP_ID})"

# -------------------------------------------------------------------------------
# Aurora PostgreSQL
# -------------------------------------------------------------------------------


TEST_DB_SUBNET_NAME="test-db-subnet"
rds__create_db_subnet_group \
    "${TEST_DB_SUBNET_NAME}" \
    "test database." \
    "${TEST_SUBNET_001_ID}" "${TEST_SUBNET_002_ID}" > /dev/null
log_info "${TEST_DB_SUBNET_NAME} was created"

TEST_DB_CLUSTER_NAME="test-db-cluster"
TEST_DB_CLUSTER_PARAMETER_NAME="test-db-cluster-parameter"
TEST_DB_PARAMETER_GROUP_FAMILY="postgres18"
TEST_DB_ENGINE="aurora-postgresql"
TEST_DB_ENGINE_VERSION="18.6"
rds__create_db_cluster_parameter_group \
    "${TEST_DB_CLUSTER_PARAMETER_NAME}" \
    "${TEST_DB_PARAMETER_GROUP_FAMILY}" \
    "DB cluster parameter for ${TEST_DB_CLUSTER_NAME}." > /dev/null
log_info "Database cluster parameter ${TEST_DB_CLUSTER_PARAMETER_NAME} was created"

DATABASE_NAME="test_db"
rds__create_db_cluster \
    "${TEST_DB_CLUSTER_NAME}" \
    "${TEST_DB_ENGINE}" \
    "${TEST_DB_ENGINE_VERSION}" \
    "${DATABASE_NAME}" \
    "${TEST_DB_CLUSTER_PARAMETER_NAME}" \
    "${TEST_DB_SUBNET_NAME}" \
    --vpc-security-group-ids "${TEST_SECURITY_GROUP_ID}" > /dev/null
log_info "Database cluster ${DATABASE_NAME} was created"

TEST_DB_INSTANCE_001_NAME="test-db-instance-001"
TEST_DB_INSTANCE_PARAMETER_001_NAME="test-db-instance-parameter-001"
rds__create_db_parameter_group \
    "${TEST_DB_INSTANCE_PARAMETER_001_NAME}" \
    "${TEST_DB_PARAMETER_GROUP_FAMILY}" \
    "DB parameter for ${TEST_DB_INSTANCE_001_NAME}." > /dev/null
log_info "Database instance parameter ${TEST_DB_INSTANCE_001_NAME} was created"

rds__create_db_instance \
    "${TEST_DB_INSTANCE_001_NAME}" \
    "${TEST_DB_CLUSTER_NAME}" \
    "${TEST_DB_ENGINE}" \
    "${TEST_DB_INSTANCE_PARAMETER_001_NAME}" > /dev/null
log_info "Database instance ${TEST_DB_INSTANCE_001_NAME} was created"


TEST_DB_INSTANCE_002_NAME="test-db-instance-002"
TEST_DB_INSTANCE_PARAMETER_002_NAME="test-db-instance-parameter-002"
rds__create_db_parameter_group \
    "${TEST_DB_INSTANCE_PARAMETER_002_NAME}" \
    "${TEST_DB_PARAMETER_GROUP_FAMILY}" \
    "DB parameter for ${TEST_DB_INSTANCE_002_NAME}." > /dev/null
log_info "Database instance parameter ${TEST_DB_INSTANCE_002_NAME} was created"

rds__create_db_instance \
    "${TEST_DB_INSTANCE_002_NAME}" \
    "${TEST_DB_CLUSTER_NAME}" \
    "${TEST_DB_ENGINE}" \
    "${TEST_DB_INSTANCE_PARAMETER_002_NAME}" > /dev/null
log_info "Database instance ${TEST_DB_INSTANCE_002_NAME} was created"

TEST_DB_CLUSTER_ENDPOINT="$(
    rds_get_db_cluster_endpoint \
        "${TEST_DB_CLUSTER_NAME}"
    )"

log_info ""
log_info ""
log_info "The Aurora PostgreSQL cluster is available at the following endpoint:"
log_info "----------------------------------------------------------------------"
log_info " Endpoint: ${TEST_DB_CLUSTER_ENDPOINT}"
log_info ""
log_info " psql example: psql postgresql://postgres:postgres@${TEST_DB_CLUSTER_ENDPOINT}/${DATABASE_NAME}"
log_info "----------------------------------------------------------------------"
