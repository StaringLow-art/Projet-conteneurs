FROM nginx:1.31-alpine3.24
ARG VERSION=dev
COPY Site/ /usr/share/nginx/html/
RUN sed -i "s/__VERSION__/${VERSION}/g" /usr/share/nginx/html/*.html
