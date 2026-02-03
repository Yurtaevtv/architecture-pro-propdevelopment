# Полностью удаляем Minikube
minikube delete #--all --purge

#Стартуем minikube
minikube start

echo " =============   создаем namespace   =================================="
kubectl apply -f 01-create-namespace.yaml

echo " =============   Пробуем создать поды из insecure-manifests   ========="
kubectl apply -f insecure-manifests/01-privileged-pod.yaml
kubectl apply -f insecure-manifests/02-hostpath-pod.yaml
kubectl apply -f insecure-manifests/03-root-user-pod.yaml


echo " =============   Пробуем создать поды из pre-secure-manifests, то есть корректные   =========="
kubectl apply -f pre-secure-manifests/01-secure.yaml


echo " ============= Настраиваем gate keeper ============== "
echo " ============= 1. Установка gate keeper ============== "
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update
kubectl create namespace gatekeeper-system
helm install gatekeeper gatekeeper/gatekeeper --namespace gatekeeper-system

echo " ============ 2. Добавляем шаблоны ограничений =========" 
kubectl apply -f gatekeeper/constraint-templates/hostpath.yaml
kubectl apply -f gatekeeper/constraint-templates/privileged.yaml
kubectl apply -f gatekeeper/constraint-templates/readonlyfile.yaml
kubectl apply -f gatekeeper/constraint-templates/runasnonroot.yaml

if ! kubectl get constrainttemplate &> /dev/null; then
    echo "[ERROR] ConstraintTemplate не создались"
    exit 1
fi

echo " ============ 2. Добавляем ограничения =========" 
kubectl apply -f gatekeeper/constraint/hostpath.yaml
kubectl apply -f gatekeeper/constraint/privileged.yaml
kubectl apply -f gatekeeper/constraint/readonlyfile.yaml
kubectl apply -f gatekeeper/constraint/runasnonroot.yaml

if ! kubectl get constraint &> /dev/null; then
    echo "[ERROR] Constraints не создались"
    exit 1
fi


echo " ============ 3. Проверяем создание неисправные поды ======= "
kubectl apply -f insecure-manifests/01-privileged-pod.yaml
kubectl apply -f insecure-manifests/02-hostpath-pod.yaml
kubectl apply -f insecure-manifests/03-root-user-pod.yaml


echo " ============ 3. Проверяем создание исправленные корректные пода ======= "
kubectl apply -f post-secure-manifests/01-secure.yaml

echo " ============ 4. Запуск работоспособности ограничений ========" 
sh validation/verify-admission.sh
