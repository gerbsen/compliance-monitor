# syntax=docker/dockerfile:1
FROM python:3.14

# Run as an unprivileged user (uid 1001) to satisfy runAsNonRoot in the chart.
RUN useradd -g users -u 1001 -m -s /bin/bash runuser
USER 1001
WORKDIR /code

# Install dependencies first so this layer is cached independently of the code.
COPY requirements.txt requirements.txt
RUN python3 -m pip install --no-cache-dir -r requirements.txt

# Application code and Jinja templates (baked in; they are app code, not config).
COPY *.py .
COPY templates/ templates/

EXPOSE 8080
CMD ["python3", "./monitor.py"]