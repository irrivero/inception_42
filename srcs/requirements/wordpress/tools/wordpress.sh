#!/bin/bash

sleep 10

if [ ! -f /var/www/html/wp-config.php ]; then

    wp core download --allow-root --path=/var/www/html

	wp config create --allow-root \
		--dbname=${MYSQL_DATABASE} \
		--dbuser=${MYSQL_USER} \
		--dbpass=${MYSQL_PASSWORD} \
		--dbhost=mariadb \
		--path=/var/www/html

	sleep 2

	wp core install --allow-root \
	 --url=${DOMAIN_NAME} \
	 --title=Inception --admin_user=${ADMIN_USER} \
	 --admin_password=${ADMIN_PASSWORD} --admin_email=${ADMIN_EMAIL} \
	 --path=/var/www/html --skip-email

	 sleep 2

	wp user create --allow-root \
	 --path=/var/www/html \
	 --user_pass=${WP_PASSWORD} \
	 --role=author ${WP_USER} ${WP_EMAIL}

fi 

exec "$@"