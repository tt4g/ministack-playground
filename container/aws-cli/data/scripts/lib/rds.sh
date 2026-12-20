#!/usr/bin/env bash

# Create DB Subnet Group.
#
# ## Arguments
#
# - 1: DB Subnet Group Name
# - 2: DB Subnet Group Description
# - 3..: Subnet IDs
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
rds__create_db_subnet_group()
{
    (
        DB_SUBNET_GROUP_NAME="${1}"
        if [ -z "${DB_SUBNET_GROUP_NAME}" ]; then
            log_err "DB Subnet Group Name is missing"
            return 1
        fi

        DB_SUBNET_GROUP_DESCRIPTION="${2}"
        if [ -z "${DB_SUBNET_GROUP_DESCRIPTION}" ]; then
            log_err "DB Subnet Group Description is missing"
            return 1
        fi

        shift 2
        SUBNET_IDS=( "${@}" )
        if [ "${#SUBNET_IDS[@]}" -eq 0 ]; then
            log_err "Subnet IDs is missing"
            return 1
        fi



        aws rds create-db-subnet-group \
            --db-subnet-group-name "${DB_SUBNET_GROUP_NAME}"  \
            --db-subnet-group-description "${DB_SUBNET_GROUP_DESCRIPTION}" \
            --subnet-ids "${SUBNET_IDS[@]}" \
            --no-cli-pager
    )

    return $?
}

# Create DB Cluster Parameter Group.
#
# ## Arguments
#
# - 1: DB Cluster Parameter Group Name
# - 2: DB Parameter Group Family
# - 3: Description
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
rds__create_db_cluster_parameter_group()
{
    (
        DB_CLUSTER_PARAMETER_GROUP_NAME="${1}"
        if [ -z "${DB_CLUSTER_PARAMETER_GROUP_NAME}" ]; then
            log_err "DB Cluster Parameter Group Name is missing"
            return 1
        fi

        DB_PARAMETER_GROUP_FAMILY="${2}"
        if [ -z "${DB_PARAMETER_GROUP_FAMILY}" ]; then
            log_err "DB Parameter Group Family is missing"
            return 1
        fi

        DESCRIPTION="${3}"
        if [ -z "${DESCRIPTION}" ]; then
            log_err "Description is missing"
            return 1
        fi



        aws rds create-db-cluster-parameter-group \
            --db-cluster-parameter-group-name "${DB_CLUSTER_PARAMETER_GROUP_NAME}" \
            --db-parameter-group-family "${DB_PARAMETER_GROUP_FAMILY}" \
            --description "${DESCRIPTION}" \
            --no-cli-pager
    )

    return $?
}

# Create DB Cluster.
#
# ## Arguments
#
# - 1: DB Cluster Identifier
# - 2: Engine
# - 3: Engine Version
# - 4: Database Name
# - 5: Database Name
# - 6: DB Subnet Group Name
# - 7: VPC Security Group IDs Name
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
rds__create_db_cluster()
{
    (
        DB_CLUSTER_IDENTIFIER="${1}"
        if [ -z "${DB_CLUSTER_IDENTIFIER}" ]; then
            log_err "DB Cluster Identifier is missing"
            return 1
        fi

        ENGINE="${2}"
        if [ -z "${ENGINE}" ]; then
            log_err "Engine is missing"
            return 1
        fi

        ENGINE_VERSION="${3}"
        if [ -z "${ENGINE_VERSION}" ]; then
            log_err "Engine Version is missing"
            return 1
        fi

        DATABASE_NAME="${4}"
        if [ -z "${DATABASE_NAME}" ]; then
            log_err "Database Name is missing"
            return 1
        fi

        DB_CLUSTER_PARAMETER_GROUP_NAME="${5}"
        if [ -z "${DB_CLUSTER_PARAMETER_GROUP_NAME}" ]; then
            log_err "DB Cluster Parameter Group Name is missing"
            return 1
        fi

        DB_SUBNET_GROUP_NAME="${6}"
        if [ -z "${DB_SUBNET_GROUP_NAME}" ]; then
            log_err "DB Subnet Group Name is missing"
            return 1
        fi

        shift 6
        VPC_SECURITY_GROUP_IDS=( "${@}" )
        if [ "${#VPC_SECURITY_GROUP_IDS[@]}" -eq 0 ]; then
            log_err "Subnet IDs is missing"
            return 1
        fi



        aws rds create-db-cluster \
            --db-cluster-identifier "${DB_CLUSTER_IDENTIFIER}" \
            --engine "${ENGINE}" \
            --engine-version "${ENGINE_VERSION}" \
            --database-name "${DATABASE_NAME}" \
            --db-cluster-parameter-group-name "${DB_CLUSTER_PARAMETER_GROUP_NAME}" \
            --db-subnet-group-name "${DB_SUBNET_GROUP_NAME}" \
            --vpc-security-group-ids "${VPC_SECURITY_GROUP_IDS[@]}" \
            --master-username postgres \
            --master-user-password postgres \
            --port 5432 \
            --enable-cloudwatch-logs-exports instance postgresql iam-db-auth-error \
            --no-cli-pager
    )

    return $?
}

# Get DB Cluster Endpoint.
#
# ## Arguments
#
# - 1: DB Cluster Identifier
#
# ## Output
#
# DB Cluster Endpoint: <HOST>:<PORT>
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
rds_get_db_cluster_endpoint()
{
    (
        DB_CLUSTER_IDENTIFIER="${1}"
        if [ -z "${DB_CLUSTER_IDENTIFIER}" ]; then
            log_err "DB Cluster Identifier is missing"
            return 1
        fi


        # `aws rds describe-db-clusters` outputs:
        #
        # ```
        # [
        #     "test-db-cluster.cluster-xxxxxxxx.us-east-1.rds.amazonaws.com",
        #     5432
        # ]
        # ```
        #
        # and then format by `jq`:
        #
        # ```
        # "test-db-cluster.cluster-xxxxxxxx.us-east-1.rds.amazonaws.com:5432"
        # ```
        aws rds describe-db-clusters \
            --db-cluster-identifier "${DB_CLUSTER_IDENTIFIER}" \
                --max-items 1 \
                --query 'DBClusters[0].[Endpoint,Port]' \
                --no-cli-pager \
            | jq -r -c '.[0] + ":" + (.[1]|tostring)'
    )


    return $?
}

# Create DB Parameter Group.
#
# ## Arguments
#
# - 1: DB Parameter Group Name
# - 2: DB Parameter Group Family
# - 3: Description
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
rds__create_db_parameter_group()
{
    (
        DB_PARAMETER_GROUP_NAME="${1}"
        if [ -z "${DB_PARAMETER_GROUP_NAME}" ]; then
            log_err "DB Parameter Group Name is missing"
            return 1
        fi

        DB_PARAMETER_GROUP_FAMILY="${2}"
        if [ -z "${DB_PARAMETER_GROUP_FAMILY}" ]; then
            log_err "DB Parameter Group Family is missing"
            return 1
        fi

        DESCRIPTION="${3}"
        if [ -z "${DESCRIPTION}" ]; then
            log_err "Description is missing"
            return 1
        fi

        aws rds create-db-parameter-group \
            --db-parameter-group-name "${DB_PARAMETER_GROUP_NAME}" \
            --db-parameter-group-family "${DB_PARAMETER_GROUP_FAMILY}" \
            --description "${DESCRIPTION}" \
            --no-cli-pager
    )

    return $?
}

# Create DB Instance.
#
# ## Arguments
#
# - 1: DB Instance Identifier
# - 2: DB Cluster Identifier
# - 3: Engine
# - 4: DB PArameter Group Name
#
# ## Return Code
#
# - 0: if successful.
# - 1: if error.
rds__create_db_instance()
{
    (
        DB_INSTANCE_IDENTIFIER="${1}"
        if [ -z "${DB_INSTANCE_IDENTIFIER}" ]; then
            log_err "DB Instance Identifier is missing"
            return 1
        fi

        DB_CLUSTER_IDENTIFIER="${2}"
        if [ -z "${DB_CLUSTER_IDENTIFIER}" ]; then
            log_err "DB Cluster Identifier is missing"
            return 1
        fi

        ENGINE="${3}"
        if [ -z "${ENGINE}" ]; then
            log_err "Engine is missing"
            return 1
        fi

        DB_PARAMETER_GROUP_NAME="${4}"
        if [ -z "${DB_PARAMETER_GROUP_NAME}" ]; then
            log_err "DB PArameter Group Name is missing"
            return 1
        fi

        aws rds create-db-instance \
            --db-instance-identifier "${DB_INSTANCE_IDENTIFIER}" \
            --db-cluster-identifier "${DB_CLUSTER_IDENTIFIER}" \
            --engine "${ENGINE}" \
            --db-parameter-group-name "${DB_PARAMETER_GROUP_NAME}" \
            --db-instance-class "db.t3.micro" \
            --no-cli-pager
    )

    return $?
}
