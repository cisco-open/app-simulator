<?php
echo "Setup ...".PHP_EOL;

$configPath = getenv('APP_CONFIG_FILE');
if ($configPath !== false && $configPath !== '') {
  $json = file_get_contents($configPath);
} elseif (file_exists('/config.json')) {
  $json = file_get_contents('/config.json');
} else {
  $json = getenv('APP_CONFIG');
}

$config = json_decode($json);
if (!$config || !isset($config->databases)) {
  fwrite(STDERR, "Expected a JSON configuration containing databases.".PHP_EOL);
  exit(1);
}

$result = "";

foreach($config->databases as $database => $tables) {
  $result .= "CREATE DATABASE ".$database.";".PHP_EOL;
  $result .= "USE ".$database.";".PHP_EOL;
  foreach($tables as $table => $columns) {
    $result .="CREATE TABLE ".$table." (".PHP_EOL;
    foreach($columns as $column) {
      if($column === 'id') {
        $result .= "  ".$column." INT(6) UNSIGNED AUTO_INCREMENT PRIMARY KEY,".PHP_EOL;
      } else {
        $result .= "  ".$column. " VARCHAR(255),".PHP_EOL;
      }
    }

    $result = substr($result,0,-2).PHP_EOL;

    $result .=') ENGINE=InnoDB;'.PHP_EOL;
  }
}

echo '=====.PHP_EOL';

echo $result;

echo '=====.PHP_EOL';

file_put_contents("/tmp/create.sql",$result);
