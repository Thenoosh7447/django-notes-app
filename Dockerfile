# ------Stage 1------

FROM python:3.9 AS stage1

WORKDIR /app/backend

RUN apt-get update \
	&& apt-get install -y gcc default-libmysqlclient-dev pkg-config \
	&& rm -r /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install mysqlclient \
	&&  pip install --no-cache-dir -r requirements.txt



# ------Stage 2------


FROM python:3.9-slim


WORKDIR /app/backend


RUN apt-get update \
        && apt-get install -y default-libmysqlclient-dev \
        && rm -r /var/lib/apt/lists/* 

EXPOSE 8000


COPY --from=stage1 /usr/local/lib/python3.9/site-packages /usr/local/lib/python3.9/site-packages
COPY --from=stage1 /usr/local/bin /usr/local/bin


COPY . .

CMD ["gunicorn", "notesapp.wsgi:application", "--bind", "0.0.0.0:8000"]

