<?php
header("Access-Control-Allow-Origin: *");
include 'db.php';

$id = $_POST['id'];

// ลบรูปก่อน
$res = $conn->query("SELECT image FROM students WHERE id=$id");
$row = $res->fetch_assoc();
unlink("../images/".$row['image']);

// ลบข้อมูล
$conn->query("DELETE FROM students WHERE id=$id");

echo json_encode(["status"=>"success"]);
?>