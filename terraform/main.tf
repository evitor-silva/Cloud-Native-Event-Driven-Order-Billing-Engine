locals {
  # Bloco de conexão SSH reutilizável
  ssh_connection = {
    type        = "ssh"
    user        = var.ssh_user
    host        = var.ssh_host
    private_key = var.ssh_private_key
  }

  # Host do Ingress via sslip.io (ex: 203.0.113.10 -> 203-0-113-10.sslip.io), que resolve para o IP da VPS
  ingress_host = "${replace(var.ssh_host, ".", "-")}.sslip.io"

  cert_manager_version = "v1.18.2"
}

resource "null_resource" "deploy_k8s_manifests" {
  depends_on = [null_resource.install_k3s]

  # Reaplica os manifests a cada execução (necessário caso o state passe a ser persistido)
  triggers = {
    always_run = timestamp()
  }

  connection {
    type        = local.ssh_connection.type
    user        = local.ssh_connection.user
    host        = local.ssh_connection.host
    private_key = local.ssh_connection.private_key
  }

  provisioner "remote-exec" {
    inline = [
      "mkdir -p /home/${var.ssh_user}/k8s-manifests"
    ]
  }

  provisioner "file" {
    source      = "${path.module}/../kubernetes-manifests/"
    destination = "/home/${var.ssh_user}/k8s-manifests"
  }

  provisioner "remote-exec" {
    inline = [
      # cert-manager precisa estar pronto antes de aplicar o ClusterIssuer e o Ingress com TLS
      "sudo k3s kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/${local.cert_manager_version}/cert-manager.yaml",
      "sudo k3s kubectl wait --for=condition=Available deployment --all -n cert-manager --timeout=300s",
      "sed -i 's/__INGRESS_HOST__/${local.ingress_host}/g' /home/${var.ssh_user}/k8s-manifests/ingress.yaml",
      "sudo k3s kubectl apply -f /home/${var.ssh_user}/k8s-manifests/",
      # Força os pods a baixarem a imagem :main mais recente
      "sudo k3s kubectl rollout restart deployment -n quarkus-app",
      "echo 'Pods e services aplicados com sucesso!'"
    ]
  }
}
