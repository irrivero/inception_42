FROM debian:bullseye

RUN apt-get update -y && apt-get upgrade -y
RUN apt-get install -y wget php7.4 php-fpm php-mysql mariadb-client

RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
	&& chmod +x wp-cli.phar \
	&& mv wp-cli.phar /usr/local/bin/wp

RUN rm -f /etc/php/7.4/fpm/pool.d/www.conf
COPY ./conf/www.conf /etc/php/7.4/fpm/pool.d/www.conf
COPY ./tools/wordpress.sh /tmp/wordpress.sh

RUN mkdir -p /run/php /var/www/html && chown -R www-data:www-data /run/php /var/www/html
EXPOSE 9000

ENTRYPOINT ["sh", "/tmp/wordpress.sh"]
CMD ["php-fpm7.4", "-F"]