{
  description = "Hiring Test Flake";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

		gcloud = pkgs.google-cloud-sdk.withExtraComponents [
			pkgs.google-cloud-sdk.components.gke-gcloud-auth-plugin
		];

		deploy = pkgs.writeShellApplication {
			name = "deploy";
			runtimeInputs = [ gcloud pkgs.kubectl pkgs.gnused ];
			text = ''
		 PROJECT=$(gcloud config get-value project)
		 REPO="wiremind"
		 NAME="webserver"
		 TAG="''${1:-v1}"
		 IMAGE="europe-west4-docker.pkg.dev/$PROJECT/$REPO/$NAME:$TAG"

		 gcloud artifacts repositories describe "$REPO" --location=europe-west4 >/dev/null 2>&1 \
		 || gcloud artifacts repositories create "$REPO" \
		 --repository-format=docker --location=europe-west4

		 # Cloud build (acces forbidden)

		 # gcloud builds submit \
		 # --region europe-west4 \
		 # --default-buckets-behavior regional-user-owned-bucket \
		 # --tag "$IMAGE" .

		 # Local build

		 gcloud auth configure-docker europe-west4-docker.pkg.dev
		 docker build -t "europe-west4-docker.pkg.dev/$PROJECT/$REPO/$NAME:$TAG" .
		 docker push "europe-west4-docker.pkg.dev/$PROJECT/$REPO/$NAME:$TAG"

		 sed "s|IMAGE_PLACEHOLDER|$IMAGE|" k8s.yaml | kubectl apply -f -
		 kubectl rollout status deployment/$NAME
		 kubectl get svc $NAME
		 '';
		};
	in {
		devShells.${system}.default = pkgs.mkShell {
			packages = [
				(pkgs.python3.withPackages (ps: [ ps.flask ps.gunicorn ]))
				gcloud
				pkgs.kubectl
			];
		};

		apps.${system}.deploy = {
			type = "app";
			program = "${deploy}/bin/deploy";
		};
	};
}
