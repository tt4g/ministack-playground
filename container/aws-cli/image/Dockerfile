# https://github.com/aws/aws-cli/blob/2.43.7/docker/Dockerfile
FROM amazon/aws-cli:2.43.7

RUN dnf update -y \
    && dnf install -y  \
        # Install `shadow-utils` because `amazonlinux/amazonlinux` image is
        # missing `useradd` and `groupadd` command.
        # See https://github.com/amazonlinux/container-images/issues/28
        shadow-utils \
    && dnf clean all

ARG AWS_CLI_USERNAME=aws-cli
ARG AWS_CLI_GROUPNAME=aws-cli
ARG AWS_CLI_UID=1000
ARG AWS_CLI_GID=1000
ARG AWS_CLI_PASSWORD=aws-cli
RUN groupadd -g "${AWS_CLI_GID}" "${AWS_CLI_GROUPNAME}" \
    && useradd -m -s /bin/bash -u "${AWS_CLI_UID}" -g "${AWS_CLI_GID}" "${AWS_CLI_USERNAME}" \
    && echo "${AWS_CLI_USERNAME}:${AWS_CLI_PASSWORD}" | chpasswd

RUN dnf remove -y \
        shadow-utils \
    && dnf clean all

USER "${AWS_CLI_USERNAME}"

ENTRYPOINT []
CMD ["/bin/bash"]
