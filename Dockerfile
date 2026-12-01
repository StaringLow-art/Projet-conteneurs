FROM nginx:1.31-alpine3.24
COPY nginx.conf /etc/nginx/nginx.conf
COPY Site/ /usr/share/nginx/html/
USER nginx
