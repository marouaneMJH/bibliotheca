all: packages move


move:
	@sudo cp target/bibliotheca.war /opt/tomcat10/webapps/
	@sudo systemctl restart tomcat


packages:
	@mvn clean package -q


clean:
	@mvn clean -q


compile:
	@mvn compile -q


run: packages move
	@echo "Application deployed to Tomcat"

