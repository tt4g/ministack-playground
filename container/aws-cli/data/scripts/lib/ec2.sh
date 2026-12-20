#!/usr/bin/env bash

# Create VPC.
#
# ## Arguments
#
# - 1: VPC Name
#
# ## Output
#
# VPC ID.
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
ec2__create_vpc()
{
    (
        VPC_NAME="$1"
        if [ -z "${VPC_NAME}" ]; then
            log_err "VPC Name is missing"
            return 1
        fi



        aws ec2 create-vpc \
            --tag-specifications "ResourceType=vpc,Tags=[{Key=Name,Value=${VPC_NAME}}]" \
            --query 'Vpc.VpcId' \
            --output text \
            --no-cli-pager
    )

    return $?
}

# Create Subnet.
#
# ## Arguments
#
# - 1: Subnet Name
# - 2: VPC ID
#
# ## Output
#
# Subnet ID.
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
ec2__create_subnet()
{
    (
        SUBNET_NAME="${1}"
        if [ -z "${SUBNET_NAME}" ]; then
            log_err "Subnet Name is missing"
            return 1
        fi

        VPC_ID="${2}"
        if [ -z "${VPC_ID}" ]; then
            log_err "VPC ID is missing"
            return 1
        fi



        aws ec2 create-subnet \
            --vpc-id "${VPC_ID}" \
            --tag-specifications "ResourceType=subnet,Tags=[{Key=Name,Value=${SUBNET_NAME}}]" \
            --query 'Subnet.SubnetId' \
            --output text \
            --no-cli-pager
    )

    return $?
}

# Create Security Group.
#
# ## Arguments
#
# - 1: Security Group Name
# - 2: VPC ID
# - 3: Description
#
# ## Output
#
# Security Group ID.
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
ec2__create_security_group()
{
    (
        SECURITY_GROUP_NAME="${1}"
        if [ -z "${SECURITY_GROUP_NAME}" ]; then
            log_err "Security Group Name is missing"
            return 1
        fi

        VPC_ID="${2}"
        if [ -z "${VPC_ID}" ]; then
            log_err "VPC ID is missing"
            return 1
        fi

        DESCRIPTION="${3}"
        if [ -z "${DESCRIPTION}" ]; then
            log_err "Description is missing"
            return 1
        fi



        aws ec2 create-security-group \
            --group-name "${SECURITY_GROUP_NAME}" \
            --vpc-id "${VPC_ID}" \
            --description "${DESCRIPTION}" \
            --tag-specifications "ResourceType=security-group,Tags=[{Key=Name,Value=${SECURITY_GROUP_NAME}}]" \
            --query 'GroupId' \
            --output text \
            --no-cli-pager
    )

    return $?
}

