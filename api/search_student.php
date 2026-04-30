<?php
header("Access-Control-Allow-Origin: *");
include 'db.php';

$keyword = $_GET['keyword'];

$result = $conn->query("SELECT * FROM students 
WHERE name LIKE '%$keyword%'");

$data = [];

while($row = $result->fetch_assoc()){
    $data[] = $row;
}

echo json_encode($data);
?>