FROM public.ecr.aws/docker/library/httpd:2.4-alpine

COPY index.html /usr/local/apache2/htdocs/index.html
COPY entrypoint.sh /entrypoint.sh

# Quita saltos de línea de Windows (CRLF) por si el archivo se editó en Windows
RUN sed -i 's/\r$//' /entrypoint.sh && chmod +x /entrypoint.sh

EXPOSE 80
CMD ["/entrypoint.sh"]
