{{- define "app.name" -}}{{ .Release.Name }}{{- end -}}
{{- define "app.image" -}}
{{- if or (not .Values.image.repository) (not .Values.image.digest) -}}
{{- fail "image.repository et image.digest sont obligatoires (images par digest uniquement)" -}}
{{- end -}}
{{ .Values.image.repository }}@{{ .Values.image.digest }}
{{- end -}}
{{- define "app.env" -}}
{{- range .Values.env }}
- name: {{ .name }}
  value: {{ .value | quote }}
{{- end }}
{{- range .Values.envFromSecrets }}
- name: {{ .name }}
  valueFrom:
    secretKeyRef: {name: {{ .secret }}, key: {{ .key }}}
{{- end }}
{{- end -}}
{{- define "app.podSecurity" -}}
automountServiceAccountToken: false
securityContext:
  runAsNonRoot: true
  runAsUser: 1000
  seccompProfile: {type: RuntimeDefault}
{{- with .Values.image.pullSecret }}
imagePullSecrets: [{name: {{ . }}}]
{{- end }}
{{- end -}}
{{- define "app.volumeMounts" -}}
- {name: tmp, mountPath: /tmp}
{{- with .Values.databaseCA.configMap }}
- {name: db-ca, mountPath: {{ $.Values.databaseCA.mountPath }}, readOnly: true}
{{- end }}
{{- end -}}
{{- define "app.volumes" -}}
- {name: tmp, emptyDir: {}}
{{- with .Values.databaseCA.configMap }}
- name: db-ca
  configMap:
    name: {{ . }}
    items: [{key: {{ $.Values.databaseCA.key }}, path: ca.crt}]
{{- end }}
{{- end -}}
{{- define "app.containerSecurity" -}}
securityContext:
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities: {drop: [ALL]}
{{- end -}}

{{- /* Dossiers inscriptibles et fichiers secrets (0.3.0) : application seulement, pas le Job de migrations. */ -}}
{{- define "app.extraVolumeMounts" -}}
{{- if .Values.persistence.enabled }}
- {name: data, mountPath: {{ required "persistence.mountPath est obligatoire" .Values.persistence.mountPath }}}
{{- end }}
{{- range $i, $d := .Values.writableDirs }}
- {name: wd-{{ $i }}, mountPath: {{ $d }}}
{{- end }}
{{- range $i, $f := .Values.secretFiles }}
{{- if $f.writable }}
- {name: sfw-{{ $i }}, mountPath: {{ dir $f.path }}}
{{- else }}
- {name: sf-{{ $i }}, mountPath: {{ $f.path }}, subPath: {{ base $f.path }}, readOnly: true}
{{- end }}
{{- end }}
{{- end -}}
{{- define "app.extraVolumes" -}}
{{- if .Values.persistence.enabled }}
- {name: data, persistentVolumeClaim: {claimName: {{ include "app.name" . }}-data}}
{{- with .Values.persistence.seed.configMap }}
- {name: data-seed, configMap: {name: {{ . }}, items: [{key: {{ required "persistence.seed.key est obligatoire" $.Values.persistence.seed.key }}, path: seed}]}}
{{- end }}
{{- end }}
{{- range $i, $d := .Values.writableDirs }}
- {name: wd-{{ $i }}, emptyDir: {}}
{{- end }}
{{- range $i, $f := .Values.secretFiles }}
- name: sf-{{ $i }}
  secret:
    secretName: {{ required "secretFiles[].secret est obligatoire" $f.secret }}
    items: [{key: {{ required "secretFiles[].key est obligatoire" $f.key }}, path: {{ base (required "secretFiles[].path est obligatoire" $f.path) }}}]
{{- if $f.writable }}
- {name: sfw-{{ $i }}, emptyDir: {}}
{{- end }}
{{- end }}
{{- end -}}
{{- /* Copie des fichiers secrets « writable » dans leur dossier inscriptible, avant le démarrage. */ -}}
{{- define "app.initContainers" -}}
{{- if and .Values.persistence.enabled .Values.persistence.seed.configMap }}
{{- $dst := printf "%s/%s" .Values.persistence.mountPath (required "persistence.seed.file est obligatoire" .Values.persistence.seed.file) }}
- name: seed-data
  image: {{ include "app.image" . }}
  # Premier démarrage seulement : le fichier n'est jamais écrasé ensuite (l'application le réécrit).
  command: ["sh", "-c", "[ -e \"$DST\" ] || cp /etc/homelab/seed/seed \"$DST\""]
  env: [{name: DST, value: {{ $dst | quote }}}]
  resources: {{ toJson .Values.resources }}
  {{- include "app.containerSecurity" . | nindent 2 }}
  volumeMounts:
    - {name: data-seed, mountPath: /etc/homelab/seed, readOnly: true}
    - {name: data, mountPath: {{ .Values.persistence.mountPath }}}
{{- end }}
{{- range $i, $f := .Values.secretFiles }}
{{- if $f.writable }}
- name: copy-secret-file-{{ $i }}
  image: {{ include "app.image" $ }}
  command: ["cp", "/etc/homelab/secret-files/{{ $i }}/{{ base $f.path }}", {{ $f.path | quote }}]
  resources: {{ toJson $.Values.resources }}
  {{- include "app.containerSecurity" $ | nindent 2 }}
  volumeMounts:
    - {name: sf-{{ $i }}, mountPath: /etc/homelab/secret-files/{{ $i }}, readOnly: true}
    - {name: sfw-{{ $i }}, mountPath: {{ dir $f.path }}}
{{- end }}
{{- end }}
{{- end -}}

{{- /* Combinaisons refusées (0.4.0). */ -}}
{{- define "app.checks" -}}
{{- if and .Values.ingress.enabled (not .Values.service.enabled) }}
{{- fail "ingress.enabled demande service.enabled" }}
{{- end }}
{{- if and .Values.persistence.enabled (ne .Values.strategy "Recreate") }}
{{- fail "persistence.enabled demande strategy: Recreate (une seule instance à la fois sur le disque)" }}
{{- end }}
{{- if and .Values.persistence.enabled (gt (int .Values.replicas) 1) }}
{{- fail "persistence.enabled demande replicas: 0 ou 1" }}
{{- end }}
{{- end -}}
