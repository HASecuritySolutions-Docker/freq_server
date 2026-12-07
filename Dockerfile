FROM python:3.13-slim

LABEL maintainer="Justin Henderson justin@hasecuritysolutions.com"

# markbaggett/freq, pinned to a known commit instead of HEAD.
ARG FREQ_COMMIT=e13f41f43e5fa027b58c6d9da09bd6f5506c488c

# git is only needed for the checkout and is purged afterwards; curl stays
# in the image for the healthcheck.
RUN pip install --no-cache-dir PySocks==1.7.1 six==1.17.0 \
    && apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends git curl ca-certificates \
    && git clone https://github.com/markbaggett/freq /opt/freq \
    && git -C /opt/freq checkout --quiet ${FREQ_COMMIT} \
    && rm -rf /opt/freq/.git \
    && mv /opt/freq/freqtable2018.freq /opt/freq/freq_table.freq \
    && apt-get purge -y --auto-remove git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir /var/log/freq \
    && ln -sf /dev/stderr /var/log/freq/freq.log \
    && useradd freq

COPY *.freq /opt/freq

RUN chown freq:freq -R /opt/freq

USER freq

EXPOSE 10004

STOPSIGNAL SIGTERM

CMD ["/usr/local/bin/python", "/opt/freq/freq_server.py", "-ip", "0.0.0.0", "10004", "/opt/freq/freq_table.freq"]
